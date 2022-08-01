# VPC
resource "aws_vpc" "acrut_vpc" {
  cidr_block           = "10.30.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true
  tags = {
    Name    = "acrut-vpc-lz"
    Env     = "dev"
    Owner   = "andreea.crut@endava.com"
    Project = "INTTP004"
  }
}

data "http" "localhost_ip" {
  url = "http://ipv4.icanhazip.com"
}

# Security group
resource "aws_security_group" "acrut_sg" {
  name        = "acrut-sg-lz"
  description = "Allow traffic"
  vpc_id      = aws_vpc.acrut_vpc.id

  ingress = [
    {
      description      = "SSH inbound"
      from_port        = 22
      to_port          = 22
      protocol         = "tcp"
      cidr_blocks      = ["${chomp(data.http.localhost_ip.body)}/32"]
      ipv6_cidr_blocks = null
      prefix_list_ids  = null
      security_groups  = null
      self             = null
    },
    {
      description      = "HTTP"
      from_port        = 80
      to_port          = 80
      protocol         = "tcp"
      cidr_blocks      = ["0.0.0.0/0"]
      ipv6_cidr_blocks = null
      prefix_list_ids  = null
      security_groups  = null
      self             = null
    },
    {
      description      = "HTTPS"
      from_port        = 443
      to_port          = 443
      protocol         = "tcp"
      cidr_blocks      = ["0.0.0.0/0"]
      ipv6_cidr_blocks = null
      prefix_list_ids  = null
      security_groups  = null
      self             = null
    }
  ]

  egress = [
    {
      description      = ""
      from_port        = 0
      to_port          = 0
      protocol         = "-1"
      cidr_blocks      = ["0.0.0.0/0"]
      ipv6_cidr_blocks = null
      prefix_list_ids  = null
      security_groups  = null
      self             = null
    }
  ]

  tags = {
    Name    = "acrut-sg-lz"
    Env     = "dev"
    Owner   = "andreea.crut@endava.com"
    Project = "INTTP004"
  }
}

# Internet gateway - enabling public subnets to access the internet
resource "aws_internet_gateway" "acrut_igw" {
  vpc_id = aws_vpc.acrut_vpc.id

  tags = {
    Name    = "acrut-igw-lz"
    Env     = "dev"
    Owner   = "andreea.crut@endava.com"
    Project = "INTTP004"
  }
}

# EIP - the EC2 instance will always have the same public IP even when stopping or terminating the instance
resource "aws_eip" "acrut_eip_nat" {
  instance = var.instance_id
  vpc      = true
  tags = {
    Name    = "acrut-eip-nat-lz"
    Env     = "dev"
    Owner   = "andreea.crut@endava.com"
    Project = "INTTP004"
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
#     Name    = "acrut-nat-gw-lz"
#     Env     = "dev"
#     Owner   = "andreea.crut@endava.com"
#     Project = "INTTP004"
#   }
# }

# Subnets
resource "aws_subnet" "acrut_public_subnet" {
  vpc_id                  = aws_vpc.acrut_vpc.id
  cidr_block              = "10.30.1.0/24"
  map_public_ip_on_launch = "true"

  tags = {
    Name    = "acrut-public-subnet-lz"
    Env     = "dev"
    Owner   = "andreea.crut@endava.com"
    Project = "INTTP004"
  }
}

# Temporary commenting as it is not needed
# resource "aws_subnet" "acrut_private_subnet" {
#   vpc_id                  = aws_vpc.acrut_vpc.id
#   cidr_block              = "10.30.3.0/24"
#   map_public_ip_on_launch = false

#   tags = {
#     Name    = "acrut-private-subnet-lz"
#     Env     = "dev"
#     Owner   = "andreea.crut@endava.com"
#     Project = "INTTP004"
#   }
# }

resource "aws_default_route_table" "acrut_df_rt" {
  default_route_table_id = aws_vpc.acrut_vpc.default_route_table_id

  # below - all traffic that is not internal is routed over the internet
  route {
    cidr_block = "0.0.0.0/0" # all ip addresses
    gateway_id = aws_internet_gateway.acrut_igw.id
  }

  tags = {
    Name    = "acrut-df-rt-lz"
    Env     = "dev"
    Owner   = "andreea.crut@endava.com"
    Project = "INTTP004"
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
