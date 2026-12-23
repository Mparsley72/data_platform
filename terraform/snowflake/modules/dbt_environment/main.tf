# One dbt environment: a database, its shared layer schemas, and the role that
# builds them.

locals {
  schema_build_privileges = [
    "USAGE",
    "CREATE TABLE",
    "CREATE VIEW",
    "CREATE DYNAMIC TABLE",
    "CREATE SEMANTIC VIEW",
  ]
}

resource "snowflake_database" "this" {
  name                        = var.database_name
  comment                     = "dbt ${var.environment} environment."
  data_retention_time_in_days = var.data_retention_time_in_days
}

resource "snowflake_schema" "layer" {
  for_each = var.layer_schemas

  database = snowflake_database.this.name
  name     = each.value
  comment  = "dbt ${lower(each.value)} models."
}

resource "snowflake_account_role" "dbt" {
  name    = var.role_name
  comment = "Builds dbt models in ${var.database_name}."
}

# Roll every custom role up to SYSADMIN so administrators can manage its objects.
resource "snowflake_grant_account_role" "dbt_to_sysadmin" {
  role_name        = snowflake_account_role.dbt.name
  parent_role_name = "SYSADMIN"
}

resource "snowflake_grant_privileges_to_account_role" "database" {
  account_role_name = snowflake_account_role.dbt.name
  privileges        = var.can_create_schemas ? ["USAGE", "CREATE SCHEMA"] : ["USAGE"]

  on_account_object {
    object_type = "DATABASE"
    object_name = snowflake_database.this.name
  }
}

resource "snowflake_grant_privileges_to_account_role" "layer_schema" {
  for_each = snowflake_schema.layer

  account_role_name = snowflake_account_role.dbt.name
  privileges        = local.schema_build_privileges

  on_schema {
    schema_name = each.value.fully_qualified_name
  }
}

resource "snowflake_grant_privileges_to_account_role" "warehouse" {
  for_each = var.warehouse_names

  account_role_name = snowflake_account_role.dbt.name
  privileges        = ["USAGE"]

  on_account_object {
    object_type = "WAREHOUSE"
    object_name = each.value
  }
}

resource "snowflake_grant_privileges_to_account_role" "raw_database" {
  account_role_name = snowflake_account_role.dbt.name
  privileges        = ["USAGE"]

  on_account_object {
    object_type = "DATABASE"
    object_name = var.raw_database_name
  }
}

resource "snowflake_grant_privileges_to_account_role" "raw_schema" {
  for_each = var.raw_schemas

  account_role_name = snowflake_account_role.dbt.name
  privileges        = ["USAGE"]

  on_schema {
    schema_name = each.value
  }
}

# Fivetran creates raw tables as sources are enabled, so grant on future tables.
resource "snowflake_grant_privileges_to_account_role" "raw_future_tables" {
  for_each = var.raw_schemas

  account_role_name = snowflake_account_role.dbt.name
  privileges        = ["SELECT"]

  on_schema_object {
    future {
      object_type_plural = "TABLES"
      in_schema          = each.value
    }
  }
}
