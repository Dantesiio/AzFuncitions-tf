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

variable "address_space" {
  type    = list(string)
  default = ["10.0.0.0/16"]
}

variable "subnet_prefix" {
  type    = string
  default = "10.0.1.0/24"
}

variable "tags" {
  type = map(string)
}

variable "allowed_ssh_cidr" {
  description = "CIDR allowed to SSH into VMs"
  type        = string
  default     = "0.0.0.0/0"
}
