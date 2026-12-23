resource "dbtcloud_project" "analytics" {
  name                     = "Data Platform"
  description              = "Banking and CRM analytics on Snowflake."
  dbt_project_subdirectory = "analytics"
}

resource "dbtcloud_repository" "analytics" {
  project_id             = dbtcloud_project.analytics.id
  remote_url             = var.repository_remote_url
  github_installation_id = var.github_installation_id
  git_clone_strategy     = "github_app"
}

resource "dbtcloud_project_repository" "analytics" {
  project_id    = dbtcloud_project.analytics.id
  repository_id = dbtcloud_repository.analytics.repository_id
}

resource "dbtcloud_global_connection" "snowflake" {
  name = "Snowflake"

  snowflake = {
    account   = var.snowflake_account
    database  = "ANALYTICS_DEV"
    warehouse = "ANALYTICS_SMALL_WH"
    role      = "ANALYTICS_DBT_DEV"
  }
}
