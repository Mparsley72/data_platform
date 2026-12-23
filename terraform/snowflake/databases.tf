# Databases are defined in config/databases.yml.

locals {
  databases = yamldecode(file("${path.module}/config/databases.yml")).databases
}

module "database" {
  source   = "./modules/database"
  for_each = local.databases

  name                        = each.key
  comment                     = each.value.comment
  schemas                     = each.value.schemas
  data_retention_time_in_days = each.value.retention_days
}
