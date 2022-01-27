terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 2.93.0"
    }
  }
}

provider "azurerm" {
  features {}
}

module "network" {
  source = "../modules/network"
}

resource "azurerm_linux_virtual_machine" "acrut_instance" {
  name                  = "acrut-instance-lz"
  location              = "francecentral"
  resource_group_name   = var.resource_group_name
  network_interface_ids = [module.network.network_interface_id]
  size                  = "Standard_B1ms"

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Premium_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "UbuntuServer"
    sku       = "18.04-LTS"
    version   = "latest"
  }

  computer_name                   = "acrut-vm"
  admin_username                  = "azureuser"
  disable_password_authentication = true

  admin_ssh_key {
    username   = "azureuser"
    public_key = file(var.PATH_TO_PUBLIC_KEY)
  }

  tags = {
    Name    = "acrut-instance-lz"
    Env     = "qa"
    Owner   = "andreea.crut@endava.com"
    Project = "INTTP004"
  }
}

# resource "azurerm_dns_a_record" "acrut_route53_record" {
#   name                = "qa.andreea.crut.az.am-isd.com"
#   zone_name           = var.dns_zone_name
#   resource_group_name = var.resource_group_name
#   ttl                 = 300
#   records             = [module.network.public_ip_id]

#   tags = {
#     Name    = "acrut-route53-record-lz"
#     Env     = "qa"
#     Owner   = "andreea.crut@endava.com"
#     Project = "INTTP004"
#   }
# }