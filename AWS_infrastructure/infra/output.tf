output "instance_public_ip" {
  value       = aws_instance.acrut_instance.public_ip
  description = "Public IP of the instance"
}