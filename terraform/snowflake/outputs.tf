output "dbt_environments" {
  description = "Database and role per environment, consumed by the dbt Cloud configuration."
  value = {
    for name, environment in module.dbt_environment : name => {
      database = environment.database_name
      role     = environment.role_name
    }
  }
}

output "fivetran_destination" {
  description = "Values the Fivetran destination needs."
  value = {
    database  = snowflake_database.raw.name
    role      = snowflake_account_role.fivetran_ingest.name
    warehouse = snowflake_warehouse.fivetran.name
    user      = snowflake_service_user.this["FIVETRAN"].name
  }
}
