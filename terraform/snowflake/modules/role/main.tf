# An account role and everything it is allowed to do, so one module call answers
# "what can this role reach?"

resource "snowflake_account_role" "this" {
  name    = var.name
  comment = var.comment
}

resource "snowflake_grant_privileges_to_account_role" "warehouse" {
  for_each = var.warehouses

  account_role_name = snowflake_account_role.this.name
  privileges        = ["USAGE"]

  on_account_object {
    object_type = "WAREHOUSE"
    object_name = each.value
  }
}

resource "snowflake_grant_privileges_to_account_role" "database" {
  for_each = var.database_grants

  account_role_name = snowflake_account_role.this.name
  privileges        = each.value.privileges

  on_account_object {
    object_type = "DATABASE"
    object_name = each.value.database
  }
}

resource "snowflake_grant_privileges_to_account_role" "schema" {
  for_each = var.schema_grants

  account_role_name = snowflake_account_role.this.name
  privileges        = each.value.privileges

  on_schema {
    schema_name = each.value.schema
  }
}

# dbt and Fivetran replace objects, so object access comes from future grants.
resource "snowflake_grant_privileges_to_account_role" "future_objects" {
  for_each = {
    for grant in flatten([
      for key, value in var.future_grants : [
        for object_type in value.object_types : {
          key         = "${key}/${object_type}"
          schema      = value.schema
          object_type = object_type
          privileges  = value.privileges
        }
      ]
    ]) : grant.key => grant
  }

  account_role_name = snowflake_account_role.this.name
  privileges        = each.value.privileges

  on_schema_object {
    future {
      object_type_plural = each.value.object_type
      in_schema          = each.value.schema
    }
  }
}
