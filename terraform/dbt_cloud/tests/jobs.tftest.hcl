# Plans the real config against a mocked provider, so no dbt Cloud account is
# needed. Per-job rules are preconditions in jobs.tf and run in every plan.
mock_provider "dbtcloud" {}

variables {
  github_installation_id = 1
  snowflake_account      = "example-account"
  private_keys = {
    UAT  = "test"
    TEST = "test"
    PROD = "test"
  }
}

run "pull_requests_build_modified_models_empty" {
  command = plan

  assert {
    condition = alltrue([
      for job in local.jobs : strcontains(job.steps[0], "state:modified+") && strcontains(job.steps[0], "--empty")
      if job.trigger == "pull_request"
    ])
    error_message = "Pull request jobs must build only modified models, without data."
  }
}

run "rna_checks_freshness_before_building" {
  command = plan

  assert {
    condition     = startswith(dbtcloud_job.this["production_rna_daily"].execute_steps[0], "dbt source freshness")
    error_message = "The daily RNA job must stop on stale sources before it builds."
  }

  assert {
    condition     = dbtcloud_job.this["production_rna_daily"].schedule_cron != null
    error_message = "The daily RNA job must be scheduled."
  }
}
