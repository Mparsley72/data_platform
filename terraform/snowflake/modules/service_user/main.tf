# A machine identity: key-pair sign-in, one role, and a network policy.

resource "snowflake_network_policy" "this" {
  name            = "${var.name}_NETWORK_POLICY"
  allowed_ip_list = var.allowed_ip_ranges
  comment         = "Limits where ${var.name} can sign in from."
}

resource "snowflake_service_user" "this" {
  name              = var.name
  comment           = var.comment
  default_role      = var.role
  default_warehouse = var.warehouse
  rsa_public_key    = var.public_key
  network_policy    = snowflake_network_policy.this.name
}

resource "snowflake_grant_account_role" "this" {
  role_name = var.role
  user_name = snowflake_service_user.this.name
}
