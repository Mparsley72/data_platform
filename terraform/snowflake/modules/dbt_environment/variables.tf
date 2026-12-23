variable "environment" {
  description = "Short environment name, such as dev or prod."
  type        = string
}

variable "database_name" {
  description = "Database that holds the environment's dbt relations."
  type        = string
}

variable "role_name" {
  description = "Account role that runs dbt in this environment."
  type        = string
}

variable "layer_schemas" {
  description = "Shared schemas to create. Empty when dbt creates per-developer schemas itself."
  type        = set(string)
  default     = []
}

variable "can_create_schemas" {
  description = "Allow dbt to create schemas for developers or pull requests. Keep false in production."
  type        = bool
  default     = false
}

variable "warehouse_names" {
  description = "Warehouses the role may use."
  type        = set(string)
}

variable "raw_database_name" {
  description = "Landing database that dbt reads from."
  type        = string
}

variable "raw_schemas" {
  description = "Fully qualified landing schema names, keyed by schema."
  type        = map(string)
}

variable "data_retention_time_in_days" {
  description = "Time Travel retention for the database."
  type        = number
  default     = 1
}
