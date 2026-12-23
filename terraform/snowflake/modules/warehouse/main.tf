resource "snowflake_warehouse" "this" {
  name                         = var.name
  warehouse_size               = var.size
  auto_suspend                 = var.auto_suspend_seconds
  auto_resume                  = true
  initially_suspended          = true
  min_cluster_count            = 1
  max_cluster_count            = var.max_cluster_count
  scaling_policy               = var.max_cluster_count > 1 ? "STANDARD" : null
  statement_timeout_in_seconds = var.statement_timeout_seconds
  resource_monitor             = var.resource_monitor
  comment                      = var.comment
}
