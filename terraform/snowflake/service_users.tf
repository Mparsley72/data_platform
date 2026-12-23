# Service users are defined in config/service_users.yml. Private keys stay in the
# secret manager of the platform that uses them.

locals {
  service_users = yamldecode(file("${path.module}/config/service_users.yml")).service_users
}

module "service_user" {
  source   = "./modules/service_user"
  for_each = local.service_users

  name              = each.key
  comment           = "Signs in from ${each.value.platform}."
  role              = module.role[each.value.role].name
  warehouse         = module.warehouse[each.value.warehouse].name
  public_key        = var.service_user_public_keys[each.key]
  allowed_ip_ranges = var.platform_ip_ranges[each.value.platform]
}
