# Sizing policy: ADR-004. Small is the default; a model opts in to medium with
# the snowflake_warehouse config.
resource "snowflake_warehouse" "dbt" {
  for_each = {
    small  = "Default compute for dbt."
    medium = "dbt models with a documented need for more compute."
  }

  name                         = "ANALYTICS_${upper(each.key)}_WH"
  warehouse_size               = upper(each.key)
  auto_suspend                 = 60
  auto_resume                  = true
  initially_suspended          = true
  statement_timeout_in_seconds = 3600
  resource_monitor             = snowflake_resource_monitor.analytics.name
  comment                      = each.value
}

resource "snowflake_warehouse" "fivetran" {
  name                = "FIVETRAN_INGEST_WH"
  warehouse_size      = "XSMALL"
  auto_suspend        = 60
  auto_resume         = true
  initially_suspended = true
  comment             = "Isolates ingestion from dbt and reporting."
}

resource "snowflake_warehouse" "reporting" {
  name                         = "REPORTING_WH"
  warehouse_size               = "XSMALL"
  auto_suspend                 = 60
  auto_resume                  = true
  initially_suspended          = true
  statement_timeout_in_seconds = 600
  resource_monitor             = snowflake_resource_monitor.analytics.name
  comment                      = "Consumer queries against production marts."
}

# Ingestion is deliberately unmonitored: suspending it would make every
# downstream dataset stale to save the smallest warehouse on the account.
resource "snowflake_resource_monitor" "analytics" {
  name            = "ANALYTICS_MONTHLY"
  credit_quota    = var.monthly_credit_quota
  frequency       = "MONTHLY"
  start_timestamp = "IMMEDIATELY"
  notify_triggers = [75, 90]
  suspend_trigger = 100
}
