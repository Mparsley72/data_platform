variable "service_user_public_keys" {
  description = "RSA public keys without PEM headers, keyed by service user."
  type        = map(string)

  validation {
    condition = alltrue([
      for user in keys(local.service_users) :
      contains(keys(var.service_user_public_keys), user)
    ])
    error_message = "Provide a public key for every user in config/service_users.yml."
  }
}

variable "platform_ip_ranges" {
  description = "Published egress IP ranges of the platforms that sign in as service users."
  type = object({
    dbt_cloud = set(string)
    fivetran  = set(string)
  })

  validation {
    condition = alltrue([
      for ranges in [var.platform_ip_ranges.dbt_cloud, var.platform_ip_ranges.fivetran] :
      length(ranges) > 0 && !contains(ranges, "0.0.0.0/0")
    ])
    error_message = "List each platform's published IP ranges. An open range defeats the network policy."
  }
}

variable "alert_recipients" {
  description = "Email addresses for platform alerts. Each must belong to a verified Snowflake user."
  type        = set(string)
}

variable "monthly_credit_quota" {
  description = "Credits per month shared by the monitored warehouses before they suspend."
  type        = number
  default     = 200
}

variable "raw_tables_loaded" {
  description = "Set to true after Fivetran's first sync to configure the tables it created."
  type        = bool
  default     = false
}
