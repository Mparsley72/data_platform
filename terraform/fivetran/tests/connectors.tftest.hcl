# Plans the real config against a mocked provider, so no account is needed.
mock_provider "fivetran" {}

variables {
  snowflake_host           = "example.snowflakecomputing.com"
  snowflake_private_key    = "test"
  rna_host                 = "rna.example.com"
  rna_database             = "rna"
  rna_user                 = "fivetran"
  rna_password             = "test"
  salesforce_client_id     = "test"
  salesforce_client_secret = "test"
  salesforce_refresh_token = "test"
}

run "sensitive_columns_never_land" {
  command = plan

  assert {
    condition = alltrue([
      for column in ["tax_identifier", "date_of_birth"] :
      fivetran_connector_schema_config.this["rna"].schemas["dbo"].tables["person"].columns[column].enabled == false
    ])
    error_message = "Tax identifiers and dates of birth must be blocked at the connector."
  }

  assert {
    condition     = fivetran_connector_schema_config.this["rna"].schema_change_handling == "BLOCK_ALL"
    error_message = "New RNA columns must be reviewed before they replicate."
  }
}

run "connectors_start_paused" {
  command = plan

  assert {
    condition     = alltrue([for schedule in fivetran_connector_schedule.this : schedule.paused])
    error_message = "Connectors start paused until the first schema sync is reviewed."
  }
}
