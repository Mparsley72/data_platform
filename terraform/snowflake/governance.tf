# PII classification and masking: ADR-009.
#
# dbt sets the PII tag on staging columns from `config.meta.pii`. The tag carries
# the masking policy and propagates to objects built from a tagged column.

locals {
  # Roles that read PII in the clear. Production dbt needs real values to build
  # names and snapshots, and Fivetran must be able to merge into tagged tables.
  # Every other role, including dev, sees masked values.
  unmasked_roles = [
    snowflake_account_role.fivetran_ingest.name,
    snowflake_account_role.pii_reader.name,
    module.dbt_environment["prod"].role_name,
  ]
}

resource "snowflake_database" "governance" {
  name    = "GOVERNANCE"
  comment = "Account-wide tags and policies."
}

resource "snowflake_schema" "governance" {
  for_each = toset(["TAGS", "POLICIES"])

  database = snowflake_database.governance.name
  name     = each.value
}

resource "snowflake_account_role" "pii_reader" {
  name    = "ANALYTICS_PII_READER"
  comment = "Grants unmasked PII. Assign to individuals with an approved need."
}

resource "snowflake_masking_policy" "pii_string" {
  name             = "PII_STRING"
  database         = snowflake_database.governance.name
  schema           = snowflake_schema.governance["POLICIES"].name
  return_data_type = "VARCHAR"
  comment          = "Masks string PII according to its classification."

  argument {
    name = "VAL"
    type = "VARCHAR"
  }

  body = <<-SQL
    case
      when ${join(" or ", [for role in local.unmasked_roles : "is_role_in_session('${role}')"])} then val
      when system$get_tag_on_current_column('GOVERNANCE.TAGS.PII') = 'EMAIL' then regexp_replace(val, '^[^@]+', '*****')
      when system$get_tag_on_current_column('GOVERNANCE.TAGS.PII') = 'ACCOUNT_NUMBER' then '*****' || right(val, 4)
      when val is null then null
      else '*****'
    end
  SQL
}

resource "snowflake_tag" "pii" {
  name                   = "PII"
  database               = snowflake_database.governance.name
  schema                 = snowflake_schema.governance["TAGS"].name
  ordered_allowed_values = ["NAME", "EMAIL", "PHONE", "ACCOUNT_NUMBER"]
  masking_policies       = [snowflake_masking_policy.pii_string.fully_qualified_name]
  propagate              = "ON_DEPENDENCY_AND_DATA_MOVEMENT"
  comment                = "Classification of personal data."
}

# Raw tables exist only after Fivetran's first sync, so their tags are applied in
# a second pass. Until then, no role other than dbt and Fivetran can read RAW.
resource "snowflake_tag_association" "raw_pii" {
  for_each = var.raw_tables_loaded ? local.raw_pii_columns : {}

  tag_id             = snowflake_tag.pii.fully_qualified_name
  tag_value          = each.key
  object_type        = "COLUMN"
  object_identifiers = each.value
}

locals {
  raw_pii_columns = {
    NAME = [
      "\"RAW\".\"RNA_DBO\".\"PERSON\".\"FIRST_NAME\"",
      "\"RAW\".\"RNA_DBO\".\"PERSON\".\"MIDDLE_NAME\"",
      "\"RAW\".\"RNA_DBO\".\"PERSON\".\"LAST_NAME\"",
      "\"RAW\".\"RNA_DBO\".\"PERSON\".\"PREFERRED_NAME\"",
      "\"RAW\".\"SALESFORCE\".\"CONTACT\".\"FIRST_NAME\"",
      "\"RAW\".\"SALESFORCE\".\"CONTACT\".\"LAST_NAME\"",
    ]
    EMAIL = [
      "\"RAW\".\"RNA_DBO\".\"PERSON\".\"EMAIL_ADDRESS\"",
      "\"RAW\".\"RNA_DBO\".\"ORG\".\"EMAIL_ADDRESS\"",
      "\"RAW\".\"SALESFORCE\".\"CONTACT\".\"EMAIL\"",
      "\"RAW\".\"SALESFORCE\".\"LEAD\".\"EMAIL\"",
    ]
    PHONE = [
      "\"RAW\".\"RNA_DBO\".\"PERSON\".\"PHONE_NUMBER\"",
      "\"RAW\".\"RNA_DBO\".\"ORG\".\"PHONE_NUMBER\"",
    ]
    ACCOUNT_NUMBER = [
      "\"RAW\".\"RNA_DBO\".\"ACCOUNT\".\"ACCOUNT_NUMBER\"",
    ]
  }
}

resource "snowflake_grant_privileges_to_account_role" "dbt_governance_database" {
  for_each = module.dbt_environment

  account_role_name = each.value.role_name
  privileges        = ["USAGE"]

  on_account_object {
    object_type = "DATABASE"
    object_name = snowflake_database.governance.name
  }
}

resource "snowflake_grant_privileges_to_account_role" "dbt_tag_schema" {
  for_each = module.dbt_environment

  account_role_name = each.value.role_name
  privileges        = ["USAGE"]

  on_schema {
    schema_name = snowflake_schema.governance["TAGS"].fully_qualified_name
  }
}

resource "snowflake_grant_privileges_to_account_role" "dbt_apply_pii_tag" {
  for_each = module.dbt_environment

  account_role_name = each.value.role_name
  privileges        = ["APPLY"]

  on_schema_object {
    object_type = "TAG"
    object_name = snowflake_tag.pii.fully_qualified_name
  }
}
