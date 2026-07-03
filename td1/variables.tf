variable "environment" {
  type        = string
  default     = "dev"
  description = "Nom de l'environnement"
}

variable "server_count" {
  type        = number
  default     = 2
  description = "Nombre de serveurs à nommer"
}

variable "password_length" {
  type        = number
  default     = 16
  description = "Longueur du mot de passe"
}