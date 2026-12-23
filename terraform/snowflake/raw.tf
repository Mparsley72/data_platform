resource "snowflake_database" "raw" {
  name                        = "RAW"
  comment                     = "Fivetran landing database. dbt reads it and never writes to it."
  data_retention_time_in_days = 7
}

resource "snowflake_schema" "raw" {
  for_each = toset(["RNA_DBO", "SALESFORCE"])

  database = snowflake_database.raw.name
  name     = each.value
  comment  = "Replicated source schema."
}

resource "snowflake_account_role" "fivetran_ingest" {
  name    = "FIVETRAN_INGEST_ROLE"
  comment = "Writes replicated sources to the RAW database."
}

resource "snowflake_grant_account_role" "fivetran_to_sysadmin" {
  role_name        = snowflake_account_role.fivetran_ingest.name
  parent_role_name = "SYSADMIN"
}

resource "snowflake_grant_privileges_to_account_role" "fivetran_database" {
  account_role_name = snowflake_account_role.fivetran_ingest.name
  privileges        = ["USAGE", "CREATE SCHEMA", "MONITOR"]

  on_account_object {
    object_type = "DATABASE"
    object_name = snowflake_database.raw.name
  }
}

resource "snowflake_grant_privileges_to_account_role" "fivetran_schema" {
  for_each = snowflake_schema.raw

  account_role_name = snowflake_account_role.fivetran_ingest.name
  privileges        = ["USAGE", "CREATE TABLE", "CREATE STAGE", "CREATE FILE FORMAT"]

  on_schema {
    schema_name = each.value.fully_qualified_name
  }
}

resource "snowflake_grant_privileges_to_account_role" "fivetran_warehouse" {
  account_role_name = snowflake_account_role.fivetran_ingest.name
  privileges        = ["USAGE"]

  on_account_object {
    object_type = "WAREHOUSE"
    object_name = snowflake_warehouse.fivetran.name
  }
}
