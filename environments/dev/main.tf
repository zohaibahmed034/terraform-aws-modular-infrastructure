# Development Environment Configuration

terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# Configure AWS Provider
provider "aws" {
  region = var.aws_region
  
  default_tags {
    tags = {
      Environment = "dev"
      Project     = "terraform-modules-lab"
      ManagedBy   = "terraform"
    }
  }
}

# Development Web Server
module "dev_web_server" {
  source = "../../modules/ec2-instance"
  
  instance_name     = "dev-web-server"
  instance_type     = "t2.micro"
  environment       = "dev"
  project           = "terraform-modules-lab"
  monitoring        = false
  root_volume_size  = 8
  
  additional_tags = {
    Owner       = "Development Team"
    Cost        = "Development"
    AutoShutdown = "true"
  }
}

# Development Database Server
module "dev_db_server" {
  source = "../../modules/ec2-instance"
  
  instance_name     = "dev-db-server"
  instance_type     = "t2.micro"
  environment       = "dev"
  project           = "terraform-modules-lab"
  monitoring        = false
  root_volume_size  = 10
  
  user_data = <<-EOF
    #!/bin/bash
    yum update -y
    yum install -y mysql-server
    systemctl start mysqld
    systemctl enable mysqld
    echo "Database server initialized" > /var/log/init.log
  EOF
  
  additional_tags = {
    Owner       = "Development Team"
    Cost        = "Development"
    Service     = "Database"
    AutoShutdown = "true"
  }
}
