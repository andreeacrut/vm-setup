terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 3.72.0"
    }
  }
}

provider "aws" {
  region = var.AWS_REGION
}

terraform {
  backend "s3" {
    bucket  = "isdint004-learning-zone"
    key     = "acrut/terraform.tfstate"
    region  = "eu-west-3"
    encrypt = true
    # dynamodb_table = "acrut-terraform-locks"
  }
}

module "network" {
  source      = "../modules/network"
  instance_id = aws_instance.acrut_instance.id
}

# Key pair
resource "aws_key_pair" "acrut_key" {
  key_name   = "acrut-key-lz"
  public_key = file("${var.PATH_TO_PUBLIC_KEY}")

  tags = {
    Env     = "dev"
    Owner   = "andreea.crut@endava.com"
    Project = "INTTP004"
  }
}

resource "aws_instance" "acrut_instance" {
  ami           = var.AMI
  instance_type = "t3.small"
  # the public SSH key
  key_name = aws_key_pair.acrut_key.key_name
  # the security group
  vpc_security_group_ids = [module.network.security_group_id]
  # the VPC subnet
  subnet_id = module.network.public_subnet_id
  # associate_public_ip_address = true
  tags = {
    Name    = "acrut-instance-lz"
    Env     = "dev"
    Owner   = "andreea.crut@endava.com"
    Project = "INTTP004"
  }
}

# resource "aws_instance" "acrut_bastion" {
#   ami           = var.AMI
#   instance_type = "t3.small"
#   # the public SSH key
#   key_name = aws_key_pair.acrut_key.key_name
#   # the security group
#   vpc_security_group_ids = [module.network.security_group_id]
#   # the VPC subnet
#   subnet_id                   = module.network.public_subnet_id
#   associate_public_ip_address = true
#   tags = {
#     Name    = "acrut-bastion-lz"
#     Env     = "dev"
#     Owner   = "andreea.crut@endava.com"
#     Project = "INTTP004"
#   }
# }


# Create it manually for the moment
# resource "aws_route53_record" "acrut_route53_record" {
#   allow_overwrite = true
#   name            = "dev.andreea.crut.lz.am-isd.com"
#   type            = "A"
#   zone_id         = var.route53_hosted_zone_id
#   ttl             = "300"
#   records         = [module.network.eip_public_ip]
# }