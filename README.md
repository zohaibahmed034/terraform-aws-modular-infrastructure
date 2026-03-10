# EC2 Instance Terraform Module

This module creates an AWS EC2 instance with configurable parameters and best practices applied.

## Features

- Configurable instance type and AMI
- Automatic security group creation with sensible defaults
- Optional Elastic IP assignment
- Encrypted root volume
- Comprehensive tagging strategy
- Default user data script for web server setup
- Support for custom user data scripts

## Usage

```hcl
module "web_server" {
  source = "./modules/ec2-instance"
  
  instance_name     = "my-web-server"
  instance_type     = "t2.micro"
  environment       = "dev"
  project           = "my-project"
  
  additional_tags = {
    Owner = "DevOps Team"
    Cost  = "Development"
  }
}
# terraform-aws-modular-infrastructure
