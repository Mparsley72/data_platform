locals {
  test_environment_id = dbtcloud_environment.deployment["test"].environment_id
  prod_environment_id = dbtcloud_environment.deployment["prod"].environment_id

  no_triggers = {
    github_webhook       = false
    git_provider_webhook = false
    schedule             = false
    on_merge             = false
  }
}

# Pull requests: validate structure and logic without reading data (ADR-008).
resource "dbtcloud_job" "pull_request" {
  name                     = "Pull request CI"
  description              = "Empty build and unit tests for modified models in an isolated schema."
  project_id               = dbtcloud_project.analytics.id
  environment_id           = local.test_environment_id
  deferring_environment_id = local.prod_environment_id
  target_name              = "test"
  num_threads              = 8

  execute_steps = [
    # Unit tests that mock `this` need the incremental table to exist, so they
    # run after the build instead of within it.
    "dbt build --select state:modified+ --empty --exclude-resource-type unit_test",
    "dbt test --select state:modified+,test_type:unit",
  ]

  triggers             = merge(local.no_triggers, { github_webhook = true, git_provider_webhook = true })
  triggers_on_draft_pr = false
}

# Merge to stage: the first run against real rows and data tests.
resource "dbtcloud_job" "stage_build" {
  name           = "Stage build"
  description    = "Full build and data tests after a merge to stage."
  project_id     = dbtcloud_project.analytics.id
  environment_id = local.test_environment_id
  target_name    = "test"
  num_threads    = 8
  execute_steps  = ["dbt build --exclude-resource-type unit_test"]
  triggers       = merge(local.no_triggers, { on_merge = true })
}

# Merge to main: deploy only what changed.
resource "dbtcloud_job" "production_deploy" {
  name                     = "Production deploy"
  description              = "Builds modified models and their children after a merge to main."
  project_id               = dbtcloud_project.analytics.id
  environment_id           = local.prod_environment_id
  deferring_environment_id = local.prod_environment_id
  target_name              = "prod"
  num_threads              = 8
  execute_steps            = ["dbt build --select state:modified+ --exclude-resource-type unit_test"]
  triggers                 = merge(local.no_triggers, { on_merge = true })
  generate_docs            = true
}

resource "dbtcloud_job" "production_hourly" {
  name           = "Production hourly"
  description    = "Checks source freshness, then builds everything dbt schedules."
  project_id     = dbtcloud_project.analytics.id
  environment_id = local.prod_environment_id
  target_name    = "prod"
  num_threads    = 8

  execute_steps = [
    # A failed step stops the job, so stale sources never reach the marts as
    # though they were current.
    "dbt source freshness",
    "dbt build --selector scheduled_build --exclude-resource-type unit_test",
  ]

  triggers      = merge(local.no_triggers, { schedule = true })
  schedule_type = "custom_cron"
  schedule_cron = "10 * * * *"
}
