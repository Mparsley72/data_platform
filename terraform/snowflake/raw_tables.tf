# Raw table settings are defined in config/raw_tables.yml. Fivetran creates these
# tables on its first sync: set raw_tables_loaded = true and apply again.

locals {
  raw_tables = yamldecode(file("${path.module}/config/raw_tables.yml"))
}

resource "snowflake_execute" "change_tracking" {
  # Quoted because USER is a reserved word.
  for_each = var.raw_tables_loaded ? {
    for table in local.raw_tables.change_tracking : table => "\"RAW\".\"${replace(table, ".", "\".\"")}\""
  } : {}

  execute = "alter table ${each.value} set change_tracking = true"
  revert  = "alter table ${each.value} set change_tracking = false"
}

resource "snowflake_tag_association" "raw_pii" {
  for_each = var.raw_tables_loaded ? local.raw_tables.pii_columns : {}

  tag_id             = snowflake_tag.pii.fully_qualified_name
  tag_value          = each.key
  object_type        = "COLUMN"
  object_identifiers = [for column in each.value : "\"RAW\".\"${replace(column, ".", "\".\"")}\""]
}
