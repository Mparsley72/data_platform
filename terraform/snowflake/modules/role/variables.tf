variable "name" {
  description = "Role name."
  type        = string
}

variable "comment" {
  description = "Who uses the role and for what."
  type        = string
}

variable "warehouses" {
  description = "Warehouses the role may use."
  type        = set(string)
  default     = []
}

variable "database_grants" {
  description = "Database privileges, under any descriptive key."
  type = map(object({
    database   = string
    privileges = set(string)
  }))
  default = {}
}

variable "schema_grants" {
  description = "Schema privileges, under any descriptive key. Schemas are fully qualified."
  type = map(object({
    schema     = string
    privileges = set(string)
  }))
  default = {}
}

variable "future_grants" {
  description = "Privileges on objects created later in a schema, under any descriptive key."
  type = map(object({
    schema       = string
    object_types = set(string)
    privileges   = set(string)
  }))
  default = {}
}
