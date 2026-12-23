output "dbt_environments" {
  description = "Database and role per environment, for the dbt Cloud configuration."
  value = {
    for name in ["DEV", "UAT", "TEST", "PROD"] : name => {
      database = module.database["ANALYTICS_${name}"].name
      role     = module.role["ANALYTICS_DBT_${name}"].name
    }
  }
}

output "fivetran_destination" {
  description = "Values the Fivetran destination needs."
  value = {
    database  = module.database["RAW"].name
    role      = module.role["FIVETRAN_INGEST_ROLE"].name
    warehouse = module.warehouse["FIVETRAN_INGEST_WH"].name
    user      = module.service_user["FIVETRAN"].name
  }
}
