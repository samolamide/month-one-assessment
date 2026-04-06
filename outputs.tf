output "vpc_id" {
  description = "The ID of the VPC"
  value       = aws_vpc.techcorp_vpc.id
}

output "load_balancer_dns_name" {
  description = "The DNS name of the Application Load Balancer"
  value       = aws_lb.techcorp_alb.dns_name
}

output "bastion_public_ip" {
  description = "The public IP address of the Bastion host"
  value       = aws_eip.bastion_eip.public_ip
}

output "web_server_1_private_ip" {
  description = "The private IP address of Web Server 1"
  value       = aws_instance.web_server_1.private_ip
}

output "web_server_2_private_ip" {
  description = "The private IP address of Web Server 2"
  value       = aws_instance.web_server_2.private_ip
}

output "db_server_private_ip" {
  description = "The private IP address of the Database Server"
  value       = aws_instance.db_server.private_ip
}

output "public_subnet_1_id" {
  description = "The ID of Public Subnet 1"
  value       = aws_subnet.public_subnet_1.id
}

output "public_subnet_2_id" {
  description = "The ID of Public Subnet 2"
  value       = aws_subnet.public_subnet_2.id
}

output "private_subnet_1_id" {
  description = "The ID of Private Subnet 1"
  value       = aws_subnet.private_subnet_1.id
}

output "private_subnet_2_id" {
  description = "The ID of Private Subnet 2"
  value       = aws_subnet.private_subnet_2.id
}
