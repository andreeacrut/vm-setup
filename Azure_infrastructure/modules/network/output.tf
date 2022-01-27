output "network_interface_id" {
  value       = azurerm_network_interface.acrut_nic.id
  description = "Id of the network interface"
}

output "public_ip_id"{
    value = azurerm_public_ip.acrut_public_ip.id
    description = "Id of the public IP needed for Route53 record"
}
