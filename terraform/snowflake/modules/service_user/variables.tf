variable "name" {
  description = "User name."
  type        = string
}

variable "comment" {
  description = "Platform that signs in as this user."
  type        = string
}

variable "role" {
  description = "The only role granted to the user."
  type        = string
}

variable "warehouse" {
  description = "Default warehouse."
  type        = string
}

variable "public_key" {
  description = "RSA public key without PEM headers."
  type        = string
}

variable "allowed_ip_ranges" {
  description = "CIDR ranges the user may sign in from."
  type        = set(string)
}
