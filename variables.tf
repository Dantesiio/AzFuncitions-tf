variable "prefix" {
  description = "Prefix used for resource names"
  type        = string
  default     = "mi-vm"
}

variable "location" {
  description = "Azure region to deploy to"
  type        = string
  default     = "eastus"
}

variable "tags" {
  description = "Map of tags applied to resources"
  type        = map(string)
  default     = { environment = "dev" }
}

variable "address_space" {
  description = "VNet address space"
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "subnet_prefix" {
  description = "Subnet prefix for VM subnet"
  type        = string
  default     = "10.0.1.0/24"
}

variable "admin_username" {
  description = "Admin username for the VM"
  type        = string
  default     = "adminuser"
}

variable "admin_password" {
  description = "(optional) Admin password for the VM. Prefer SSH key for auth."
  type        = string
  sensitive   = true
  default     = ""
}

variable "ssh_public_key" {
  description = "SSH public key for login. If provided, password auth will be disabled."
  type        = string
  default     = ""
}

variable "vm_size" {
  description = "Size of the VM"
  type        = string
  default     = "Standard_B1s"
}

variable "allowed_ssh_cidr" {
  description = "CIDR allowed to access SSH (default 0.0.0.0/0). Use /32 to restrict to a single IP."
  type        = string
  default     = "0.0.0.0/0"
}

