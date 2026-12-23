variable "name" {
  description = "Database name."
  type        = string
}

variable "comment" {
  description = "What the database holds."
  type        = string
}

variable "schemas" {
  description = "Schemas to create, as a map of name to comment."
  type        = map(string)
  default     = {}
}

variable "data_retention_time_in_days" {
  description = "Time Travel retention."
  type        = number
  default     = 1

  validation {
    condition     = var.data_retention_time_in_days >= 0 && var.data_retention_time_in_days <= 90
    error_message = "Time Travel retention must be between 0 and 90 days."
  }
}
