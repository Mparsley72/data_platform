resource "snowflake_database" "this" {
  name                        = var.name
  comment                     = var.comment
  data_retention_time_in_days = var.data_retention_time_in_days
}

resource "snowflake_schema" "this" {
  for_each = var.schemas

  database = snowflake_database.this.name
  name     = each.key
  comment  = each.value
}
