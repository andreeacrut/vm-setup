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
    bucket  = "acrut-bucket-lz"
    key     = "acrut-terraform/terraform.tfstate"
    region  = "eu-west-3"
    encrypt = true
    # dynamodb_table = "acrut-terraform-locks"
  }
}

module "network" {
  source      = "../modules/network"
  instance_id = aws_instance.acrut_instance.id
}

resource "aws_s3_bucket" "acrut_vm_setup_bucket" {
  bucket = "acrut-bucket-lz"
  # Enable versioning so we can see the full revision history of our
  # state files
  versioning {
    enabled = true
  }
  # Enable server-side encryption by default
  server_side_encryption_configuration {
    rule {
      apply_server_side_encryption_by_default {
        sse_algorithm = "AES256"
      }
    }
  }

  tags = {
    Name    = "acrut-bucket-lz"
    Env     = "dev"
    Owner   = "andreea.crut@endava.com"
    Project = "INTTP004"
  }
}

# resource "aws_dynamodb_table" "acrut_terraform_locks" {
#   name     = "acrut-terraform-locks"
#   hash_key = "LockID"
#   attribute {
#     name = "LockID"
#     type = "S"
#   }

#   tags = {
#     env     = "dev"
#     owner   = "andreea.crut@endava.com"
#     project = "INTTP004"
#   }
# }

# Key pair
resource "aws_key_pair" "acrut_key" {
  key_name   = "acrut-key"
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
  subnet_id                   = module.network.private_subnet_id
  associate_public_ip_address = true
  tags = {
    Name    = "acrut-instance-lz"
    Env     = "dev"
    Owner   = "andreea.crut@endava.com"
    Project = "INTTP004"
  }
}