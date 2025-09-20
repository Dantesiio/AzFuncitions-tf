terraform {
  required_version = ">= 1.0.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
  }

  # Backend configuration is intentionally left as an example below.
  # For production state locking and remote state, configure an Azure Storage
  # backend and remove the comment block after creating the storage account.
  # backend "azurerm" {
  #   resource_group_name  = "rg-terraform-backend"
  #   storage_account_name = "stterraformstate123"
  #   container_name       = "tfstate"
  #   key                  = "mi-vm-azure.terraform.tfstate"
  # }
}

provider "azurerm" {
  features {}
}

# Create a central resource group for this deployment.
resource "azurerm_resource_group" "rg" {
  name     = "${var.prefix}-rg"
  location = var.location
  tags     = var.tags
}

# Network module: virtual network, subnet, public IP, NSG
module "network" {
  source              = "./modules/network"
  prefix              = var.prefix
  location            = var.location
  resource_group_name = azurerm_resource_group.rg.name
  address_space       = var.address_space
  subnet_prefix       = var.subnet_prefix
  tags                = var.tags
}

# VM module: creates NIC and VM and associates to the subnet/public ip created in network
module "vm" {
  source              = "./modules/vm"
  prefix              = var.prefix
  location            = var.location
  resource_group_name = azurerm_resource_group.rg.name
  subnet_id           = module.network.subnet_id
  public_ip_id        = module.network.public_ip_id
  nsg_id              = module.network.nsg_id
  admin_username      = var.admin_username
  ssh_public_key      = var.ssh_public_key
  vm_size             = var.vm_size
  tags                = var.tags
}

output "public_ip" {
  description = "Public IP address of the VM"
  value       = module.network.public_ip_address
}

output "vm_id" {
  description = "ID of the Azure VM"
  value       = module.vm.vm_id
}
