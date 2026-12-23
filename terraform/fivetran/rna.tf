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
