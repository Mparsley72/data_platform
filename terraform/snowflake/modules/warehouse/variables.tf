variable "name" {
  description = "Warehouse name."
  type        = string
}

variable "comment" {
  description = "Workload the warehouse serves."
  type        = string
}

variable "size" {
  description = "Warehouse size. Larger sizes need a new ADR, not just a new value."
  type        = string
  default     = "XSMALL"

  validation {
    condition     = contains(["XSMALL", "SMALL", "MEDIUM"], var.size)
    error_message = "ADR-004 allows XSMALL, SMALL, and MEDIUM."
  }
}

variable "auto_suspend_seconds" {
  description = "Idle seconds before the warehouse suspends."
  type        = number
  default     = 60
}

variable "max_cluster_count" {
  description = "Clusters to scale out to under concurrency. More than one requires Enterprise Edition."
  type        = number
  default     = 1
}

variable "statement_timeout_seconds" {
  description = "Longest a single statement may run."
  type        = number
  default     = 3600
}

variable "resource_monitor" {
  description = "Resource monitor that limits the warehouse, or null for none."
  type        = string
  default     = null
}
