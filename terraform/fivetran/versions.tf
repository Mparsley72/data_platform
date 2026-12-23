terraform {
  required_version = ">= 1.11.0"
  required_providers {
    fivetran = {
      source  = "fivetran/fivetran"
      version = "= 1.9.57"
    }
  }
}
