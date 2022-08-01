variable "AWS_REGION" {
  type    = string
  default = "eu-west-3"
}

variable "AMI" {
  type    = string
  default = "ami-0437c35e3a539dd86"
}
variable "PATH_TO_PRIVATE_KEY" {
  default = ""
}

variable "PATH_TO_PUBLIC_KEY" {
  default = "../../AWS_keys/acrut-key-lz.pub"
}

variable "KEY_NAME"{
  default = "acrut-key-lz"
}

variable "route53_hosted_zone_id" {
  default = "Z02440561TMMSKM7QMYOT"
}