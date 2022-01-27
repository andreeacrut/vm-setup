variable "resource_group_location" {
  default = "France Central"
  type    = string
}

variable "resource_group_name" {
  default = "learning-zone"
  type    = string
}

variable "PATH_TO_PUBLIC_KEY" {
  default = "../../Azure_keys/acrut-key-azure.pub"
}

variable "dns_zone_name" {
  default = "az.am-isd.com"
  type    = string
}