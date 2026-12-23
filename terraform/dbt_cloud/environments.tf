locals {
  deployment_environments = {
    test = {
      name            = "Test"
      deployment_type = "staging"
      branch          = "stage"
      private_key     = var.test_private_key
    }
    prod = {
      name            = "Production"
      deployment_type = "production"
      branch          = "main"
      private_key     = var.prod_private_key
    }
  }
}

resource "dbtcloud_environment" "development" {
  project_id    = dbtcloud_project.analytics.id
  name          = "Development"
  type          = "development"
  dbt_version   = "latest"
  connection_id = dbtcloud_global_connection.snowflake.id
}

resource "dbtcloud_snowflake_credential" "deployment" {
  for_each = toset(["test", "prod"])

  project_id  = dbtcloud_project.analytics.id
  auth_type   = "keypair"
  user        = "DBT_CLOUD_${upper(each.key)}"
  database    = "ANALYTICS_${upper(each.key)}"
  role        = "ANALYTICS_DBT_${upper(each.key)}"
  warehouse   = "ANALYTICS_SMALL_WH"
  schema      = "DBT_DEFAULT"
  num_threads = 8

  # Write-only: the key is sent to dbt Cloud and never stored in state. Increment
  # the version when rotating it.
  private_key_wo         = local.deployment_environments[each.key].private_key
  private_key_wo_version = var.private_key_version
}

resource "dbtcloud_environment" "deployment" {
  for_each = toset(["test", "prod"])

  project_id        = dbtcloud_project.analytics.id
  name              = local.deployment_environments[each.key].name
  type              = "deployment"
  deployment_type   = local.deployment_environments[each.key].deployment_type
  use_custom_branch = true
  custom_branch     = local.deployment_environments[each.key].branch
  dbt_version       = "latest"
  connection_id     = dbtcloud_global_connection.snowflake.id
  credential_id     = dbtcloud_snowflake_credential.deployment[each.key].credential_id
}
