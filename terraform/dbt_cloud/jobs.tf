# Jobs are defined in config/jobs.yml.

locals {
  jobs = yamldecode(file("${path.module}/config/jobs.yml")).jobs

  job_keys = ["name", "description", "environment", "trigger", "cron", "defer_to", "threads", "generate_docs", "steps"]

  triggers = {
    pull_request = { github_webhook = true, git_provider_webhook = true, on_merge = false, schedule = false }
    merge        = { github_webhook = false, git_provider_webhook = false, on_merge = true, schedule = false }
    schedule     = { github_webhook = false, git_provider_webhook = false, on_merge = false, schedule = true }
  }
}

resource "dbtcloud_job" "this" {
  for_each = local.jobs

  project_id               = dbtcloud_project.analytics.id
  name                     = each.value.name
  description              = each.value.description
  environment_id           = dbtcloud_environment.deployment[each.value.environment].environment_id
  deferring_environment_id = try(dbtcloud_environment.deployment[each.value.defer_to].environment_id, null)
  target_name              = lower(each.value.environment)
  num_threads              = each.value.threads
  execute_steps            = each.value.steps
  generate_docs            = try(each.value.generate_docs, false)
  triggers                 = local.triggers[each.value.trigger]
  triggers_on_draft_pr     = false
  schedule_type            = each.value.trigger == "schedule" ? "custom_cron" : null
  schedule_cron            = try(each.value.cron, null)

  lifecycle {
    precondition {
      condition     = length(setsubtract(keys(each.value), local.job_keys)) == 0
      error_message = "Job ${each.key} has unknown keys: ${join(", ", setsubtract(keys(each.value), local.job_keys))}."
    }
    precondition {
      condition     = (each.value.trigger == "schedule") == can(each.value.cron)
      error_message = "Job ${each.key}: set cron when the trigger is schedule, and only then."
    }
    precondition {
      condition     = contains(keys(local.environments), try(each.value.defer_to, each.value.environment))
      error_message = "Job ${each.key} defers to an environment that environments.yml does not define."
    }
    precondition {
      condition     = each.value.environment == "UAT" || !strcontains(join(" ", each.value.steps), "--empty")
      error_message = "Job ${each.key} uses --empty outside UAT, which would replace real tables with empty ones."
    }
  }
}
