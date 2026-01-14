terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 4.65.0"
    }
  }
}

provider "aws" {
  region = var.AWS_REGION 
  profile = "endava"
}

terraform {
  backend "s3" {
    bucket  = "acrut-tf-state-bucket"
    key     = "cka/terraform.tfstate"
    region  = "eu-west-1"
    encrypt = true
  }
}

module "network" {
  source      = "../modules/network"
  instance_id = aws_instance.acrut_master.id
}

resource "aws_s3_bucket" "acrut-tf-bucket" {
  bucket = "acrut-tf-bucket"

  tags = {
    Name  = "acrut-tf-bucket"
    Owner = "andreea.crut@endava.com"
  }
}

# Key pair
resource "aws_key_pair" "acrut_key" {
  key_name   = "acrut-key"
  public_key = file("${var.PATH_TO_PUBLIC_KEY}")

  tags = {
    Owner = "andreea.crut@endava.com"
  }
}

resource "aws_instance" "acrut_master" {
  ami           = var.AMI
  instance_type = "t3.small"
  # the public SSH key
  key_name = aws_key_pair.acrut_key.key_name
  # the security group
  vpc_security_group_ids = [module.network.public_security_group_id]
  # the VPC subnet
  subnet_id = module.network.public_subnet_id
  tags = {
    Name  = "acrut-master"
    Owner = "andreea.crut@endava.com"
  }
}

resource "aws_instance" "acrut_worker" {
  ami           = var.AMI
  instance_type = "t3.small"
  # the public SSH key
  key_name = aws_key_pair.acrut_key.key_name
  # the security group
  vpc_security_group_ids = [module.network.private_security_group_id]
  # the VPC subnet
  subnet_id                   = module.network.private_subnet_id
  tags = {
    Name  = "acrut-worker"
    Owner = "andreea.crut@endava.com"
  }
}


# Create it manually for the moment
# resource "aws_route53_record" "acrut_route53_record" {
#   allow_overwrite = true
#   name            = "dev.andreea.crut.lz.am-isd.com"
#   type            = "A"
#   zone_id         = var.route53_hosted_zone_id
#   ttl             = "300"
#   records         = [module.network.eip_public_ip]
# }