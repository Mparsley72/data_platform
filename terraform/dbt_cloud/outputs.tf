output "project_id" {
  description = "dbt Cloud project ID."
  value       = dbtcloud_project.analytics.id
}

output "production_environment_id" {
  description = "Environment whose state pull request builds defer to."
  value       = dbtcloud_environment.deployment["prod"].environment_id
}
