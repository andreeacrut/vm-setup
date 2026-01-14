output "public_subnet_id" {
  value       = aws_subnet.acrut_public_subnet.id
  description = "ID of the public subnet"
}

output "private_subnet_id" {
  value       = aws_subnet.acrut_private_subnet.id
  description = "ID of the private subnet for availability zone 1"
}

output "vpc_id" {
  value       = aws_vpc.acrut_vpc.id
  description = "ID of the VPC"
}

output "public_security_group_id" {
  value       = aws_security_group.acrut_sg_public.id
  description = "ID of the public security group"
}

output "private_security_group_id" {
  value       = aws_security_group.acrut_sg_private.id
  description = "ID of the private security group"
}


output "eip_public_ip"{
    value = aws_eip.acrut_eip.public_ip
    description = "Public IP of the Elastic EIP"
}