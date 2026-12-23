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
