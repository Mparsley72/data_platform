# PII classification and masking: ADR-009.
#
# dbt sets the PII tag on staging columns from `config.meta.pii`. The tag carries
# the masking policy and propagates to objects built from a tagged column.

locals {
  pii_tag = "${module.database["GOVERNANCE"].name}.TAGS.PII"

  # Every role without `pii: clear` in config/roles.yml sees masked values.
  unmasked_roles = [for role, config in local.roles : module.role[role].name if try(config.pii, "masked") == "clear"]
}

resource "snowflake_masking_policy" "pii_string" {
  name             = "PII_STRING"
  database         = module.database["GOVERNANCE"].name
  schema           = "POLICIES"
  return_data_type = "VARCHAR"
  comment          = "Masks string PII according to its classification."

  argument {
    name = "VAL"
    type = "VARCHAR"
  }

  body = <<-SQL
    case
      when ${join(" or ", [for role in local.unmasked_roles : "is_role_in_session('${role}')"])} then val
      when system$get_tag_on_current_column('${local.pii_tag}') = 'EMAIL' then regexp_replace(val, '^[^@]+', '*****')
      when system$get_tag_on_current_column('${local.pii_tag}') = 'ACCOUNT_NUMBER' then '*****' || right(val, 4)
      when val is null then null
      else '*****'
    end
  SQL

  depends_on = [module.database["GOVERNANCE"]]
}

resource "snowflake_tag" "pii" {
  name                   = "PII"
  database               = module.database["GOVERNANCE"].name
  schema                 = "TAGS"
  ordered_allowed_values = keys(local.raw_tables.pii_columns)
  masking_policies       = [snowflake_masking_policy.pii_string.fully_qualified_name]
  propagate              = "ON_DEPENDENCY_AND_DATA_MOVEMENT"
  comment                = "Classification of personal data."
}

resource "snowflake_grant_privileges_to_account_role" "dbt_apply_pii_tag" {
  for_each = { for role, config in local.roles : role => module.role[role].name if try(config.tags_pii, false) }

  account_role_name = each.value
  privileges        = ["APPLY"]

  on_schema_object {
    object_type = "TAG"
    object_name = snowflake_tag.pii.fully_qualified_name
  }
}
