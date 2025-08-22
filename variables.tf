# General Variables
variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
  default     = "rg-windows-server"
}

variable "location" {
  description = "Azure region for resources"
  type        = string
  default     = "East US"
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default = {
    Environment = "Production"
    Project     = "Windows Server VM"
    ManagedBy   = "Terraform"
  }
}

# Network Variables
variable "vnet_name" {
  description = "Name of the virtual network"
  type        = string
  default     = "vnet-windows-server"
}

variable "vnet_address_space" {
  description = "Address space for the virtual network"
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "subnet_name" {
  description = "Name of the subnet"
  type        = string
  default     = "subnet-windows-server"
}

variable "subnet_address_prefix" {
  description = "Address prefix for the subnet"
  type        = string
  default     = "10.0.1.0/24"
}

# VM Variables
variable "vm_name" {
  description = "Name of the virtual machine"
  type        = string
  default     = "vm-windows-server"
}

variable "vm_size" {
  description = "Size of the virtual machine"
  type        = string
  default     = "Standard_D2s_v3"
}

variable "admin_username" {
  description = "Admin username for the VM"
  type        = string
  default     = "azureuser"
}

variable "admin_password" {
  description = "Admin password for the VM"
  type        = string
  sensitive   = true
}

# Security Variables
variable "whitelisted_ips" {
  description = "List of IP addresses allowed to connect via RDP"
  type        = list(string)
  default     = []
}

variable "nsg_name" {
  description = "Name of the network security group"
  type        = string
  default     = "nsg-windows-server"
}
