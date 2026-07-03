resource "random_pet" "server_name" {
  count  = var.server_count
  prefix = var.environment
  length = 2
}

resource "random_password" "db_password" {
  length          = var.password_length
  special         = true
  override_special = "!#$%&*()-_=+[]{}<>:?"
}

locals {
  server_names = [for s in random_pet.server_name : s.id]
}