# Table selection and schedules are defined in config/connectors.yml.

locals {
  connectors = yamldecode(file("${path.module}/config/connectors.yml")).connectors

  connector_ids = {
    rna        = fivetran_connector.rna.id
    salesforce = fivetran_connector.salesforce.id
  }
}

resource "fivetran_connector_schema_config" "this" {
  for_each = local.connectors

  connector_id           = local.connector_ids[each.key]
  schema_change_handling = each.value.schema_changes

  schemas = {
    for schema, tables in each.value.schemas : schema => {
      enabled = true
      tables = {
        for table, options in tables : table => {
          enabled = true
          columns = can(options.blocked_columns) ? {
            for column in options.blocked_columns : column => { enabled = false }
          } : null
        }
      }
    }
  }
}

resource "fivetran_connector_schedule" "this" {
  for_each = local.connectors

  connector_id   = local.connector_ids[each.key]
  sync_frequency = tostring(each.value.sync_minutes)
  schedule_type  = "auto"
  paused         = var.paused

  # Select tables before the first sync, or blocked columns would land once.
  depends_on = [fivetran_connector_schema_config.this]
}
