variable "AWS_REGION" {
  type    = string
  default = "eu-central-1"
}

variable "AMI" {
  type    = string
  default = "ami-0d497a49e7d359666"
}
variable "PATH_TO_PRIVATE_KEY" {
  default = ""
}

variable "PATH_TO_PUBLIC_KEY" {
  default = "../../AWS_keys/acrut-key.pub"
}

variable "KEY_NAME" {
  default = "acrut-key"
}

# variable "route53_hosted_zone_id" {
#   default = "Z02440561TMMSKM7QMYOT"
# }