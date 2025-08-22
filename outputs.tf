# Resource Group Output
output "resource_group_name" {
  description = "Name of the resource group"
  value       = azurerm_resource_group.rg.name
}

output "resource_group_location" {
  description = "Location of the resource group"
  value       = azurerm_resource_group.rg.location
}

# Network Outputs
output "virtual_network_name" {
  description = "Name of the virtual network"
  value       = azurerm_virtual_network.vnet.name
}

output "subnet_name" {
  description = "Name of the subnet"
  value       = azurerm_subnet.subnet.name
}

output "subnet_address_prefix" {
  description = "Address prefix of the subnet"
  value       = azurerm_subnet.subnet.address_prefixes[0]
}

# VM Outputs
output "vm_name" {
  description = "Name of the virtual machine"
  value       = azurerm_windows_virtual_machine.vm.name
}

output "vm_public_ip" {
  description = "Public IP address of the virtual machine"
  value       = azurerm_public_ip.pip.ip_address
}

output "vm_private_ip" {
  description = "Private IP address of the virtual machine"
  value       = azurerm_network_interface.nic.private_ip_address
}

# Security Outputs
output "nsg_name" {
  description = "Name of the network security group"
  value       = azurerm_network_security_group.nsg.name
}

output "whitelisted_ips" {
  description = "List of whitelisted IP addresses for RDP access"
  value       = var.whitelisted_ips
}

# Connection Information
output "rdp_connection_info" {
  description = "RDP connection information"
  value = {
    public_ip = azurerm_public_ip.pip.ip_address
    username  = var.admin_username
    port      = "3389"
  }
}

output "connection_instructions" {
  description = "Instructions for connecting to the VM"
  value = <<-EOT
    To connect to your Windows Server VM:
    
    1. Use an RDP client (like Remote Desktop Connection on Windows or Microsoft Remote Desktop on Mac)
    2. Connect to: ${azurerm_public_ip.pip.ip_address}:3389
    3. Username: ${var.admin_username}
    4. Password: (the one you set in terraform.tfvars)
    
    Note: Only whitelisted IP addresses can connect via RDP.
    Current whitelisted IPs: ${join(", ", var.whitelisted_ips)}
    
    To add more IPs, update the whitelisted_ips list in terraform.tfvars and run:
    terraform plan
    terraform apply
  EOT
}
