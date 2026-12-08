terraform {
  required_version = ">= 1.8.0"
  required_providers {
    fivetran = {
      source  = "fivetran/fivetran"
      version = "= 1.9.57"
    }
  }
}
