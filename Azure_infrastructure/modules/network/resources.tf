provider "azurerm" {
  features {}
}

# private network
resource "azurerm_virtual_network" "acrut_vn" {
  name                = "acrut-vn-lz"
  address_space       = ["10.30.0.0/16"] #private IP range that can be used
  location            = "francecentral"
  resource_group_name = var.resource_group_name

  tags = {
    Name    = "acrut-vn-lz"
    Env     = "qa"
    Owner   = "andreea.crut@endava.com"
    Project = "INTTP004"
  }
}

resource "azurerm_subnet" "acrut_public_subnet" {
  name                 = "acrut-public-subnet-lz"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.acrut_vn.name
  address_prefixes     = ["10.30.1.0/24"]
}

# resource "azurerm_subnet" "acrut_private_subnet" {
#   name                 = "acrut-private-subnet-lz"
#   resource_group_name  = var.resource_group_name
#   virtual_network_name = azurerm_virtual_network.acrut_vn.name
#   address_prefixes     = ["10.30.2.0/24"]
# }

resource "azurerm_public_ip" "acrut_public_ip" {
  name                = "acrut-public-ip-lz"
  location            = "francecentral"
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"

  tags = {
    Name    = "acrut-public-ip-lz"
    Env     = "qa"
    Owner   = "andreea.crut@endava.com"
    Project = "INTTP004"
  }
}

resource "azurerm_network_interface" "acrut_nic" {
  name                = "acrut-nic-lz"
  location            = var.resource_group_location
  resource_group_name = var.resource_group_name

  ip_configuration {
    name                          = "acrut-nic-configuration"
    subnet_id                     = azurerm_subnet.acrut_public_subnet.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.acrut_public_ip.id
  }

  tags = {
    Name    = "acrut-nic-lz"
    Env     = "qa"
    Owner   = "andreea.crut@endava.com"
    Project = "INTTP004"
  }
}

resource "azurerm_network_security_group" "acrut_sg" {
  name                = "acrut-sg-lz"
  location            = var.resource_group_location
  resource_group_name = var.resource_group_name

  tags = {
    Name    = "acrut-sg-lz"
    Env     = "qa"
    Owner   = "andreea.crut@endava.com"
    Project = "INTTP004"
  }
}

resource "azurerm_network_security_rule" "acrut_SSH_rule"{
    name = "SSH_inbound"
    priority                    = 100
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "22"
  source_address_prefix       = "79.112.121.184/32"
  destination_address_prefix  = "*"
  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.acrut_sg.name
} 

resource "azurerm_network_security_rule" "acrut_HTTP_rule"{
    name = "HTTP_inbound"
    priority                    = 101
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "80"
  source_address_prefix       = "*"
    destination_address_prefix  = "*"
  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.acrut_sg.name
} 

resource "azurerm_network_security_rule" "acrut_HTTPS_rule"{
    name = "HTTPS_inbound"
    priority                    = 102
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "443"
  source_address_prefix       = "*"
  destination_address_prefix  = "*"
  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.acrut_sg.name
} 

resource "azurerm_network_interface_security_group_association" "acrut_nic_sg_assoc" {
  network_interface_id      = azurerm_network_interface.acrut_nic.id
  network_security_group_id = azurerm_network_security_group.acrut_sg.id
}