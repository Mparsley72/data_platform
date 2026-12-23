# Warehouses are defined in config/warehouses.yml.

locals {
  warehouses = yamldecode(file("${path.module}/config/warehouses.yml")).warehouses
}

module "warehouse" {
  source   = "./modules/warehouse"
  for_each = local.warehouses

  name                      = each.key
  size                      = each.value.size
  comment                   = each.value.comment
  max_cluster_count         = try(each.value.max_clusters, 1)
  statement_timeout_seconds = try(each.value.statement_timeout_seconds, 3600)
  resource_monitor          = try(each.value.monitored, true) ? snowflake_resource_monitor.analytics.name : null
}

resource "snowflake_resource_monitor" "analytics" {
  name            = "ANALYTICS_MONTHLY"
  credit_quota    = var.monthly_credit_quota
  frequency       = "MONTHLY"
  start_timestamp = "IMMEDIATELY"
  notify_triggers = [75, 90]
  suspend_trigger = 100
}
