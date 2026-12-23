# Read-only access to production data products.

locals {
  reader_schemas = { for name in ["MARTS", "INTEGRATIONS"] :
    name => module.dbt_environment["prod"].layer_schema_names[name]
  }

  reader_future_grants = {
    for pair in setproduct(keys(local.reader_schemas), ["TABLES", "VIEWS", "DYNAMIC TABLES", "SEMANTIC VIEWS"]) :
    "${pair[0]}_${replace(pair[1], " ", "_")}" => {
      schema_name = local.reader_schemas[pair[0]]
      object_type = pair[1]
    }
  }
}

resource "snowflake_account_role" "reader" {
  name    = "ANALYTICS_PROD_READER"
  comment = "Reads production marts and integrations. Sees masked PII."
}

resource "snowflake_grant_account_role" "reader_to_sysadmin" {
  role_name        = snowflake_account_role.reader.name
  parent_role_name = "SYSADMIN"
}

resource "snowflake_grant_privileges_to_account_role" "reader_database" {
  account_role_name = snowflake_account_role.reader.name
  privileges        = ["USAGE"]

  on_account_object {
    object_type = "DATABASE"
    object_name = module.dbt_environment["prod"].database_name
  }
}

resource "snowflake_grant_privileges_to_account_role" "reader_schema" {
  for_each = local.reader_schemas

  account_role_name = snowflake_account_role.reader.name
  privileges        = ["USAGE"]

  on_schema {
    schema_name = each.value
  }
}

# dbt replaces relations on every build, so access has to come from future grants.
resource "snowflake_grant_privileges_to_account_role" "reader_future_select" {
  for_each = local.reader_future_grants

  account_role_name = snowflake_account_role.reader.name
  privileges        = ["SELECT"]

  on_schema_object {
    future {
      object_type_plural = each.value.object_type
      in_schema          = each.value.schema_name
    }
  }
}

resource "snowflake_grant_privileges_to_account_role" "reader_warehouse" {
  account_role_name = snowflake_account_role.reader.name
  privileges        = ["USAGE"]

  on_account_object {
    object_type = "WAREHOUSE"
    object_name = snowflake_warehouse.reporting.name
  }
}
