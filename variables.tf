variable "admin_username" {
  type        = string
  description = "Usuario administrador de la VM"
  default     = "adminuser"
}

variable "admin_password" {
  type        = string
  description = "Contraseña administrador de la VM"
  sensitive   = true
}
