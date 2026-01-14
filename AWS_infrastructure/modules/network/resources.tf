# VPC
resource "aws_vpc" "acrut_vpc" {
  cidr_block           = "10.30.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true
  tags = {
    Name    = "acrut-vpc"
    Owner   = "andreea.crut@endava.com"
  }
}

data "http" "localhost_ip" {
  url = "http://ipv4.icanhazip.com"
}

# Security groups
resource "aws_security_group" "acrut_sg_public" {
  name        = "acrut-sg-public"
  description = "Allow SSH traffic to master node"
  vpc_id      = aws_vpc.acrut_vpc.id

  ingress {
      description      = "SSH inbound"
      from_port        = 22
      to_port          = 22
      protocol         = "tcp"
      cidr_blocks      = ["${chomp(data.http.localhost_ip.body)}/32"]
  }

  egress {
      description      = ""
      from_port        = 0
      to_port          = 0
      protocol         = "-1"
      cidr_blocks      = ["0.0.0.0/0"]
  }

  tags = {
    Name    = "acrut-sg-public"
    Owner   = "andreea.crut@endava.com"
  }
}

resource "aws_security_group" "acrut_sg_private" {
  name        = "acrut-sg-private"
  description = "Allow SSH traffic from master node to worker"
  vpc_id      = aws_vpc.acrut_vpc.id

  ingress {
      description      = "SSH inbound"
      from_port        = 22
      to_port          = 22
      protocol         = "tcp"
      cidr_blocks      = [aws_subnet.acrut_public_subnet.cidr_block]
  }

  egress {
      description      = ""
      from_port        = 0
      to_port          = 0
      protocol         = "-1"
      cidr_blocks      = ["0.0.0.0/0"]
  }

  tags = {
    Name    = "acrut-sg"
    Owner   = "andreea.crut@endava.com"
  }
}

# Internet gateway - enabling public subnets to access the internet
resource "aws_internet_gateway" "acrut_igw" {
  vpc_id = aws_vpc.acrut_vpc.id

  tags = {
    Name    = "acrut-igw"
    Owner   = "andreea.crut@endava.com"
  }
}

# EIP - the EC2 instance will always have the same public IP even when stopping or terminating the instance
resource "aws_eip" "acrut_eip" {
  instance = var.instance_id
  vpc      = true
  tags = {
    Name    = "acrut-eip"
    Owner   = "andreea.crut@endava.com"
  }
}

# instances in a private subnet can connect to services outside their VPC but external services cannot instantiate a connection with those instances
# resource "aws_nat_gateway" "acrut_nat_gw" {
#   allocation_id = aws_eip.acrut_eip_nat.id
#   subnet_id     = aws_subnet.acrut_public_subnet.id
#   #   depends_on = [
#   #     aws_internet_gateway.acrut_igw
#   #   ]
#   tags = {
#     Name    = "acrut-nat-gw"
#     Owner   = "andreea.crut@endava.com"
#   }
# }

# Subnets
resource "aws_subnet" "acrut_public_subnet" {
  vpc_id                  = aws_vpc.acrut_vpc.id
  cidr_block              = "10.30.1.0/24"
  map_public_ip_on_launch = "true"

  tags = {
    Name    = "acrut-public-subnet"
    Owner   = "andreea.crut@endava.com"
  }
}

resource "aws_subnet" "acrut_private_subnet" {
  vpc_id                  = aws_vpc.acrut_vpc.id
  cidr_block              = "10.30.2.0/24"
  map_public_ip_on_launch = false

  tags = {
    Name    = "acrut-private-subnet"
    Owner   = "andreea.crut@endava.com"
  }
}

resource "aws_default_route_table" "acrut_df_rt" {
  default_route_table_id = aws_vpc.acrut_vpc.default_route_table_id

  # below - all traffic that is not internal is routed over the internet
  route {
    cidr_block = "0.0.0.0/0" # all ip addresses
    gateway_id = aws_internet_gateway.acrut_igw.id
  }

  tags = {
    Name    = "acrut-df-rt"
    Owner   = "andreea.crut@endava.com"
  }
}

resource "aws_route_table_association" "acrut_df_rt_asoc" {
  subnet_id      = aws_subnet.acrut_public_subnet.id
  route_table_id = aws_default_route_table.acrut_df_rt.id
}


# resource "aws_route_table" "acrut_rt_nat" {
#   vpc_id = aws_vpc.acrut_vpc.id
#   # below - all traffic that is not internal is routed over the internet
#   route {
#     cidr_block = "0.0.0.0/0" # all ip addresses
#     gateway_id = aws_nat_gateway.acrut_nat_gw.id
#   }

#   tags = {
#     Name    = "acrut-rt-nat-lz"
#     Env     = "dev"
#     Owner   = "andreea.crut@endava.com"
#     Project = "INTTP004"
#   }
# }

# resource "aws_route_table_association" "acrut_rt_nat_asoc" {
#   subnet_id      = aws_subnet.acrut_private_subnet.id
#   route_table_id = aws_route_table.acrut_rt_nat.id
# }
