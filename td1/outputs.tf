output "server_names" {
  value = local.server_names
}

output "db_password" {
  value     = random_password.db_password.result
  sensitive = true
}

output "environment" {
  value = var.environment
}