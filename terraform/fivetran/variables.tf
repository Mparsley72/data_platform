variable "fivetran_region" {
  description = "Fivetran data processing region."
  type        = string
  default     = "GCP_US_CENTRAL1"
}

variable "paused" {
  description = "Whether connector schedules are paused. Unpause after reviewing the first schema sync."
  type        = bool
  default     = true
}

variable "snowflake_host" {
  description = "Snowflake account host, such as xy12345.snowflakecomputing.com."
  type        = string
}

variable "snowflake_private_key" {
  description = "Private key of the FIVETRAN service user."
  type        = string
  sensitive   = true
}

variable "rna_host" {
  description = "Hostname of the RNA SQL Server."
  type        = string
}

variable "rna_port" {
  description = "SQL Server listener port."
  type        = number
  default     = 1433
}

variable "rna_database" {
  description = "RNA database name."
  type        = string
}

variable "rna_user" {
  description = "Read-only SQL Server login for Fivetran."
  type        = string
}

variable "rna_password" {
  description = "Password of the RNA login."
  type        = string
  sensitive   = true
}

variable "salesforce_client_id" {
  description = "Client ID of the Salesforce connected app."
  type        = string
  sensitive   = true
}

variable "salesforce_client_secret" {
  description = "Client secret of the Salesforce connected app."
  type        = string
  sensitive   = true
}

variable "salesforce_refresh_token" {
  description = "OAuth refresh token of the Salesforce integration user."
  type        = string
  sensitive   = true
}
