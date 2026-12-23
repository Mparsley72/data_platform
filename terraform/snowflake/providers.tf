provider "snowflake" {
  preview_features_enabled = [
    "snowflake_alert_resource",
    "snowflake_email_notification_integration_resource",
  ]
}
