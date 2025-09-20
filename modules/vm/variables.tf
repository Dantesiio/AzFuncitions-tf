variable "prefix" {
  type    = string
  default = "mi-vm"
}

variable "location" {
  type    = string
  default = "eastus"
}

variable "resource_group_name" {
  type = string
}

variable "subnet_id" {
  type = string
}

variable "public_ip_id" {
  type = string
}

variable "nsg_id" {
  type = string
}

variable "admin_username" {
  type    = string
  default = "adminuser"
}

variable "admin_password" {
  type      = string
  sensitive = true
  default   = ""
}

variable "ssh_public_key" {
  type    = string
  default = ""
}

variable "vm_size" {
  type    = string
  default = "Standard_B1s"
}

variable "tags" {
  type = map(string)
}
