resource "fivetran_connector" "rna" {
  group_id = fivetran_group.analytics.id
  service  = "sql_server"

  # Fivetran appends the source schema, so dbo lands in rna_dbo.
  destination_schema {
    prefix = "rna"
  }

  config {
    host          = var.rna_host
    port          = var.rna_port
    database      = var.rna_database
    user          = var.rna_user
    password      = var.rna_password
    update_method = "NATIVE_UPDATE"
  }

  depends_on = [fivetran_destination.snowflake]
}

# New source tables and columns stay blocked until they are reviewed. For a core
# banking system, an unreviewed column is more likely to be sensitive than useful.
resource "fivetran_connector_schema_config" "rna" {
  connector_id           = fivetran_connector.rna.id
  schema_change_handling = "BLOCK_ALL"

  schemas = {
    dbo = {
      enabled = true
      tables = {
        person = {
          enabled = true
          # Never replicated. Identity matching happens in the stewardship process.
          columns = {
            tax_identifier = { enabled = false }
            date_of_birth  = { enabled = false }
          }
        }
        org = {
          enabled = true
          columns = {
            tax_identifier = { enabled = false }
          }
        }
        account                     = { enabled = true }
        account_party_role          = { enabled = true }
        account_transaction         = { enabled = true }
        loan                        = { enabled = true }
        product                     = { enabled = true }
        branch                      = { enabled = true }
        customer_identity_crosswalk = { enabled = true }
      }
    }
  }
}

resource "fivetran_connector_schedule" "rna" {
  connector_id   = fivetran_connector.rna.id
  sync_frequency = "15"
  schedule_type  = "auto"
  paused         = var.paused

  depends_on = [fivetran_connector_schema_config.rna]
}
