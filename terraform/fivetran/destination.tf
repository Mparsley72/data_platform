resource "fivetran_group" "analytics" {
  name = "data_platform"
}

resource "fivetran_destination" "snowflake" {
  group_id         = fivetran_group.analytics.id
  service          = "snowflake"
  region           = var.fivetran_region
  time_zone_offset = "-6"

  config {
    host                      = var.snowflake_host
    port                      = 443
    database                  = "RAW"
    auth                      = "KEY_PAIR"
    user                      = "FIVETRAN"
    private_key               = var.snowflake_private_key
    is_private_key_encrypted  = false
    role                      = "FIVETRAN_INGEST_ROLE"
    default_virtual_warehouse = "FIVETRAN_INGEST_WH"
  }
}
