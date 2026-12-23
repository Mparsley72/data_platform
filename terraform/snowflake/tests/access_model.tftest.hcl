# Plans the real config against a mocked provider, so no account is needed.
mock_provider "snowflake" {}

variables {
  service_user_public_keys = {
    DBT_CLOUD_UAT  = "test"
    DBT_CLOUD_TEST = "test"
    DBT_CLOUD_PROD = "test"
    FIVETRAN       = "test"
  }
  platform_ip_ranges = {
    dbt_cloud = ["192.0.2.0/28"]
    fivetran  = ["198.51.100.0/29"]
  }
  alert_recipients = ["data-platform@example.com"]
}

run "environments_have_expected_databases" {
  command = plan

  assert {
    condition = toset([for name in keys(module.database) : name if startswith(name, "ANALYTICS_")]) == toset([
      "ANALYTICS_DEV", "ANALYTICS_UAT", "ANALYTICS_TEST", "ANALYTICS_PROD",
    ])
    error_message = "The analytics databases must be DEV, UAT, TEST, and PROD."
  }
}

run "production_dbt_cannot_create_schemas" {
  command = plan

  assert {
    condition     = !contains(local.roles["ANALYTICS_DBT_PROD"].databases["ANALYTICS_PROD"], "CREATE SCHEMA")
    error_message = "Production schemas are created through Terraform only."
  }

  assert {
    condition     = contains(local.roles["ANALYTICS_DBT_UAT"].databases["ANALYTICS_UAT"], "CREATE SCHEMA")
    error_message = "UAT needs CREATE SCHEMA for pull request schemas."
  }
}

run "uat_stays_off_the_medium_warehouse" {
  command = plan

  assert {
    condition     = !contains(local.roles["ANALYTICS_DBT_UAT"].warehouses, "ANALYTICS_MEDIUM_WH")
    error_message = "UAT builds are empty and must not use the medium warehouse."
  }
}

run "only_dbt_prod_writes_to_production" {
  command = plan

  assert {
    condition = alltrue([
      for role, schemas in local.role_schemas : role == "ANALYTICS_DBT_PROD" || alltrue([
        for schema, level in schemas : contains(["read", "use"], level) if startswith(schema, "ANALYTICS_PROD.")
      ])
    ])
    error_message = "Only ANALYTICS_DBT_PROD may build in ANALYTICS_PROD."
  }
}

run "wildcards_cover_every_schema" {
  command = plan

  assert {
    condition     = length([for schema in keys(local.role_schemas["ANALYTICS_DBT_PROD"]) : schema if startswith(schema, "ANALYTICS_PROD.")]) == 6
    error_message = "ANALYTICS_PROD.* must expand to all six layer schemas."
  }
}

run "raw_table_settings_wait_for_the_first_sync" {
  command = plan

  assert {
    condition     = length(snowflake_execute.change_tracking) == 0 && length(snowflake_tag_association.raw_pii) == 0
    error_message = "Raw tables do not exist before the first sync."
  }
}

run "raw_table_settings_apply_after_the_first_sync" {
  command = plan

  variables {
    raw_tables_loaded = true
  }

  assert {
    condition     = length(snowflake_execute.change_tracking) == 4
    error_message = "Every Salesforce source of a Dynamic Table needs change tracking."
  }
}

run "open_network_policy_is_rejected" {
  command = plan

  variables {
    platform_ip_ranges = {
      dbt_cloud = ["0.0.0.0/0"]
      fivetran  = ["198.51.100.0/29"]
    }
  }

  expect_failures = [var.platform_ip_ranges]
}
