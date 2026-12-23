# Roles are defined in config/roles.yml.

locals {
  role_config   = yamldecode(file("${path.module}/config/roles.yml"))
  roles         = local.role_config.roles
  access_levels = local.role_config.access_levels

  # Expand DATABASE.* to one entry per schema: role => { "DATABASE.SCHEMA" = level }.
  role_schemas = {
    for role, config in local.roles : role => merge([
      for pattern, level in config.schemas : (
        endswith(pattern, ".*")
        ? { for schema in keys(local.databases[trimsuffix(pattern, ".*")].schemas) : "${trimsuffix(pattern, ".*")}.${schema}" => level }
        : { (pattern) = level }
      )
    ]...)
  }

  # Referencing module outputs makes grants wait for the schemas to exist.
  schema_ids = merge([
    for database, module_output in module.database : {
      for schema, id in module_output.schemas : "${database}.${schema}" => id
    }
  ]...)

  role_inheritance = merge([
    for role, config in local.roles : {
      for parent in config.inherited_by : "${role}/${parent}" => { role = role, parent = parent }
    }
  ]...)
}

module "role" {
  source   = "./modules/role"
  for_each = local.roles

  name       = each.key
  comment    = each.value.comment
  warehouses = [for name in each.value.warehouses : module.warehouse[name].name]

  database_grants = {
    for database, privileges in each.value.databases : database => {
      database   = module.database[database].name
      privileges = privileges
    }
  }

  schema_grants = {
    for schema, level in local.role_schemas[each.key] : schema => {
      schema     = local.schema_ids[schema]
      privileges = local.access_levels[level].schema
    }
  }

  future_grants = {
    for schema, level in local.role_schemas[each.key] : schema => {
      schema       = local.schema_ids[schema]
      object_types = local.access_levels[level].future_objects.types
      privileges   = local.access_levels[level].future_objects.privileges
    }
    if can(local.access_levels[level].future_objects)
  }
}

# Outside the module, because a role can inherit another role from the same file.
resource "snowflake_grant_account_role" "inheritance" {
  for_each = local.role_inheritance

  role_name        = module.role[each.value.role].name
  parent_role_name = contains(keys(local.roles), each.value.parent) ? module.role[each.value.parent].name : each.value.parent

  lifecycle {
    precondition {
      condition     = contains(concat(keys(local.roles), ["SYSADMIN"]), each.value.parent)
      error_message = "${each.value.role} is inherited by ${each.value.parent}, which roles.yml does not define."
    }
  }
}
