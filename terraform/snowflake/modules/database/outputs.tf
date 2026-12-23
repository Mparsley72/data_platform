output "name" {
  description = "Database name."
  value       = snowflake_database.this.name
}

output "schemas" {
  description = "Fully qualified schema names, keyed by schema."
  value       = { for name, schema in snowflake_schema.this : name => schema.fully_qualified_name }
}
