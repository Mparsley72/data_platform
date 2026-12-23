# Service users authenticate with key pairs. Private keys stay in the secret
# manager of the consuming platform; only public keys pass through Terraform.

locals {
  service_users = {
    DBT_CLOUD_TEST = {
      role      = module.dbt_environment["test"].role_name
      warehouse = snowflake_warehouse.dbt["small"].name
    }
    DBT_CLOUD_PROD = {
      role      = module.dbt_environment["prod"].role_name
      warehouse = snowflake_warehouse.dbt["small"].name
    }
    FIVETRAN = {
      role      = snowflake_account_role.fivetran_ingest.name
      warehouse = snowflake_warehouse.fivetran.name
    }
  }
}

resource "snowflake_service_user" "this" {
  for_each = local.service_users

  name              = each.key
  default_role      = each.value.role
  default_warehouse = each.value.warehouse
  rsa_public_key    = var.service_user_public_keys[each.key]
}

resource "snowflake_grant_account_role" "service_user" {
  for_each = local.service_users

  role_name = each.value.role
  user_name = snowflake_service_user.this[each.key].name
}
