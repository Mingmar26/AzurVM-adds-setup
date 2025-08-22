# Network Security Group
resource "azurerm_network_security_group" "nsg" {
  name                = var.nsg_name
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  tags                = var.tags
}

# RDP Rule - Allow RDP from whitelisted IPs only
resource "azurerm_network_security_rule" "rdp_rule" {
  count                     = length(var.whitelisted_ips) > 0 ? 1 : 0
  name                      = "Allow-RDP"
  priority                  = 1000
  direction                 = "Inbound"
  access                    = "Allow"
  protocol                  = "Tcp"
  source_port_range         = "*"
  destination_port_range    = "3389"
  source_address_prefixes   = var.whitelisted_ips
  destination_address_prefix = "*"
  resource_group_name       = azurerm_resource_group.rg.name
  network_security_group_name = azurerm_network_security_group.nsg.name
}

# Deny all other inbound traffic
resource "azurerm_network_security_rule" "deny_all_inbound" {
  name                      = "Deny-All-Inbound"
  priority                  = 4096
  direction                 = "Inbound"
  access                    = "Deny"
  protocol                  = "*"
  source_port_range         = "*"
  destination_port_range    = "*"
  source_address_prefix     = "*"
  destination_address_prefix = "*"
  resource_group_name       = azurerm_resource_group.rg.name
  network_security_group_name = azurerm_network_security_group.nsg.name
}

# Allow all outbound traffic
resource "azurerm_network_security_rule" "allow_all_outbound" {
  name                      = "Allow-All-Outbound"
  priority                  = 1000
  direction                 = "Outbound"
  access                    = "Allow"
  protocol                  = "*"
  source_port_range         = "*"
  destination_port_range    = "*"
  source_address_prefix     = "*"
  destination_address_prefix = "*"
  resource_group_name       = azurerm_resource_group.rg.name
  network_security_group_name = azurerm_network_security_group.nsg.name
}

# Associate NSG with the subnet
resource "azurerm_subnet_network_security_group_association" "nsg_association" {
  subnet_id                 = azurerm_subnet.subnet.id
  network_security_group_id = azurerm_network_security_group.nsg.id
}
