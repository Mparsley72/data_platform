# Snowflake refreshes production Dynamic Tables between dbt runs, so a failed
# refresh never fails a dbt job. This alert is what notices it.

resource "snowflake_email_notification_integration" "platform" {
  name               = "PLATFORM_EMAIL"
  enabled            = true
  allowed_recipients = var.alert_recipients
  comment            = "Platform health alerts."
}

resource "snowflake_alert" "dynamic_table_refresh_failed" {
  name      = "DYNAMIC_TABLE_REFRESH_FAILED"
  database  = module.database["GOVERNANCE"].name
  schema    = "MONITORING"
  warehouse = module.warehouse["DYNAMIC_TABLE_WH"].name
  enabled   = true
  comment   = "Emails the platform team when a production Dynamic Table fails to refresh."

  alert_schedule {
    interval = 60
  }

  condition = <<-SQL
    select 1
    from table(${module.database["ANALYTICS_PROD"].name}.information_schema.dynamic_table_refresh_history(
      name_prefix => '${module.database["ANALYTICS_PROD"].name}.',
      data_timestamp_start => dateadd(minute, -60, current_timestamp()),
      error_only => true
    ))
  SQL

  action = <<-SQL
    call system$send_email(
      '${snowflake_email_notification_integration.platform.name}',
      '${join(",", var.alert_recipients)}',
      'Dynamic Table refresh failed in ${module.database["ANALYTICS_PROD"].name}',
      'Check dynamic_table_refresh_history for state_message.'
    )
  SQL

  depends_on = [module.database["GOVERNANCE"]]
}
