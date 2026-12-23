variable "repository_remote_url" {
  description = "Git SSH URL of this repository."
  type        = string
  default     = "git@github.com:Mparsley72/data_platform.git"
}

variable "github_installation_id" {
  description = "Installation ID of the dbt Cloud GitHub App."
  type        = number
}

variable "snowflake_account" {
  description = "Snowflake account identifier, such as myorg-myaccount."
  type        = string
}

variable "test_private_key" {
  description = "Private key of the DBT_CLOUD_TEST service user."
  type        = string
  sensitive   = true
  ephemeral   = true
}

variable "prod_private_key" {
  description = "Private key of the DBT_CLOUD_PROD service user."
  type        = string
  sensitive   = true
  ephemeral   = true
}

variable "private_key_version" {
  description = "Increment to send rotated private keys to dbt Cloud."
  type        = number
  default     = 1
}
