# Outputs for EC2 Instance Module

output "instance_id" {
  description = "ID of the EC2 instance"
  value       = aws_instance.this.id
}

output "instance_arn" {
  description = "ARN of the EC2 instance"
  value       = aws_instance.this.arn
}

output "instance_state" {
  description = "State of the EC2 instance"
  value       = aws_instance.this.instance_state
}

output "public_ip" {
  description = "Public IP address of the instance"
  value       = aws_instance.this.public_ip
}

output "private_ip" {
  description = "Private IP address of the instance"
  value       = aws_instance.this.private_ip
}

output "public_dns" {
  description = "Public DNS name of the instance"
  value       = aws_instance.this.public_dns
}

output "private_dns" {
  description = "Private DNS name of the instance"
  value       = aws_instance.this.private_dns
}

output "security_group_ids" {
  description = "List of security group IDs attached to the instance"
  value       = aws_instance.this.vpc_security_group_ids
}

output "subnet_id" {
  description = "Subnet ID where the instance is launched"
  value       = aws_instance.this.subnet_id
}

output "availability_zone" {
  description = "Availability zone of the instance"
  value       = aws_instance.this.availability_zone
}

output "key_name" {
  description = "Key pair name used for the instance"
  value       = aws_instance.this.key_name
}

output "elastic_ip" {
  description = "Elastic IP address (if created)"
  value       = length(aws_eip.this) > 0 ? aws_eip.this[0].public_ip : null
}

output "instance_tags" {
  description = "Tags applied to the instance"
  value       = aws_instance.this.tags
}

output "root_volume_id" {
  description = "ID of the root volume"
  value       = aws_instance.this.root_block_device[0].volume_id
}
