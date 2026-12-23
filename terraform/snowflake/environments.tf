locals {
  layer_schemas = toset([
    "STAGING",
    "INTERMEDIATE",
    "CURATED",
    "MARTS",
    "INTEGRATIONS",
    "DBT_DEFAULT",
  ])

  small  = snowflake_warehouse.dbt["small"].name
  medium = snowflake_warehouse.dbt["medium"].name

  environments = {
    # dbt creates <DEVELOPER>_<LAYER> schemas here, so none are predefined.
    dev = {
      layer_schemas      = toset([])
      can_create_schemas = true
      warehouse_names    = [local.small, local.medium]
      retention_days     = 1
    }
    # Hosts both the shared stage build and per-pull-request schemas.
    test = {
      layer_schemas      = local.layer_schemas
      can_create_schemas = true
      warehouse_names    = [local.small, local.medium]
      retention_days     = 1
    }
    # Empty builds only, so the medium warehouse is unnecessary. Set
    # DBT_HEAVY_WAREHOUSE to the small warehouse when targeting it.
    ci = {
      layer_schemas      = local.layer_schemas
      can_create_schemas = true
      warehouse_names    = [local.small]
      retention_days     = 0
    }
    prod = {
      layer_schemas      = local.layer_schemas
      can_create_schemas = false
      warehouse_names    = [local.small, local.medium]
      retention_days     = 7
    }
  }
}

module "dbt_environment" {
  source   = "./modules/dbt_environment"
  for_each = local.environments

  environment                 = each.key
  database_name               = "ANALYTICS_${upper(each.key)}"
  role_name                   = "ANALYTICS_DBT_${upper(each.key)}"
  layer_schemas               = each.value.layer_schemas
  can_create_schemas          = each.value.can_create_schemas
  warehouse_names             = each.value.warehouse_names
  data_retention_time_in_days = each.value.retention_days
  raw_database_name           = snowflake_database.raw.name
  raw_schemas                 = { for name, schema in snowflake_schema.raw : name => schema.fully_qualified_name }
}
