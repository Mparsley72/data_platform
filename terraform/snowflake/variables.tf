variable "service_user_public_keys" {
  description = "RSA public keys for service users, without PEM headers, keyed by user name."
  type        = map(string)

  validation {
    condition = alltrue([
      for user in ["DBT_CLOUD_TEST", "DBT_CLOUD_PROD", "FIVETRAN"] : contains(keys(var.service_user_public_keys), user)
    ])
    error_message = "Provide a public key for DBT_CLOUD_TEST, DBT_CLOUD_PROD, and FIVETRAN."
  }
}

variable "monthly_credit_quota" {
  description = "Credits per month shared by the dbt and reporting warehouses before they suspend."
  type        = number
  default     = 200
}

variable "raw_tables_loaded" {
  description = "Set to true after Fivetran's first sync to tag PII columns in RAW."
  type        = bool
  default     = false
}
