# Environments and variables are defined in config/environments.yml.

locals {
  environment_config = yamldecode(file("${path.module}/config/environments.yml"))
  environments       = local.environment_config.environments
}

resource "dbtcloud_environment" "development" {
  project_id    = dbtcloud_project.analytics.id
  name          = "Development"
  type          = "development"
  dbt_version   = "latest"
  connection_id = dbtcloud_global_connection.snowflake.id
}

resource "dbtcloud_snowflake_credential" "deployment" {
  for_each = local.environments

  project_id  = dbtcloud_project.analytics.id
  auth_type   = "keypair"
  user        = "DBT_CLOUD_${each.key}"
  database    = "ANALYTICS_${each.key}"
  role        = "ANALYTICS_DBT_${each.key}"
  warehouse   = "ANALYTICS_SMALL_WH"
  schema      = "DBT_DEFAULT"
  num_threads = each.value.threads

  # Write-only: the key is sent to dbt Cloud and never stored in state. Increment
  # the version when rotating it.
  private_key_wo         = var.private_keys[each.key]
  private_key_wo_version = var.private_key_version
}

resource "dbtcloud_environment" "deployment" {
  for_each = local.environments

  project_id        = dbtcloud_project.analytics.id
  name              = each.value.name
  type              = "deployment"
  deployment_type   = try(each.value.deployment_type, null)
  use_custom_branch = true
  custom_branch     = each.value.branch
  dbt_version       = "latest"
  connection_id     = dbtcloud_global_connection.snowflake.id
  credential_id     = dbtcloud_snowflake_credential.deployment[each.key].credential_id
}

resource "dbtcloud_environment_variable" "this" {
  for_each = local.environment_config.variables

  project_id = dbtcloud_project.analytics.id
  name       = each.key

  environment_values = merge(
    { project = each.value.default },
    { for key, value in each.value.overrides : dbtcloud_environment.deployment[key].name => value },
  )
}
