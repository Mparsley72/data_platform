resource "fivetran_connector" "salesforce" {
  group_id = fivetran_group.analytics.id
  service  = "salesforce"

  destination_schema {
    name = "salesforce"
  }

  auth {
    client_access {
      client_id     = var.salesforce_client_id
      client_secret = var.salesforce_client_secret
    }
    refresh_token = var.salesforce_refresh_token
  }

  depends_on = [fivetran_destination.snowflake]
}

# New fields on selected objects are allowed; new objects are not.
resource "fivetran_connector_schema_config" "salesforce" {
  connector_id           = fivetran_connector.salesforce.id
  schema_change_handling = "ALLOW_COLUMNS"

  schemas = {
    salesforce = {
      enabled = true
      tables = {
        for object in ["account", "contact", "lead", "opportunity", "opportunity_history", "user"] :
        object => { enabled = true }
      }
    }
  }
}

resource "fivetran_connector_schedule" "salesforce" {
  connector_id   = fivetran_connector.salesforce.id
  sync_frequency = "15"
  schedule_type  = "auto"
  paused         = var.paused

  depends_on = [fivetran_connector_schema_config.salesforce]
}
