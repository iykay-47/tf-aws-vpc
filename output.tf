output "vpc_id" {
  value = aws_vpc.example.id
}

output "web_instance_ip" {
  value = aws_instance.web[*].public_ip
}

output "bastion_eips" {
  description = "List of bastion Elastic IPs"
  value       = aws_eip.bastion_eip[*].public_ip
}

output "db_instance_ip" {
  value = aws_instance.db[*].private_ip
}

output "aws_availability_zones" {
  value = data.aws_availability_zones.azs.names
}

output "ssh_key_name" {
  description = "Name of the SSH key pair"
  value       = aws_key_pair.emage_tech_key.key_name
}

output "ssh_private_key_path" {
  description = "Path to the private SSH key file"
  value       = local_sensitive_file.private_key_pem.filename
  sensitive   = true
}