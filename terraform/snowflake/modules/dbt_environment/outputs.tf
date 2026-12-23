output "database_name" {
  description = "Environment database."
  value       = snowflake_database.this.name
}

output "role_name" {
  description = "dbt execution role."
  value       = snowflake_account_role.dbt.name
}

output "layer_schema_names" {
  description = "Fully qualified layer schema names, keyed by schema."
  value       = { for name, schema in snowflake_schema.layer : name => schema.fully_qualified_name }
}
