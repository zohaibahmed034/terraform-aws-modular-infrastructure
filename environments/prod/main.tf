# Production Environment Configuration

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
      Environment = "prod"
      Project     = "terraform-modules-lab"
      ManagedBy   = "terraform"
    }
  }
}

# Production Web Server 1
module "prod_web_server_1" {
  source = "../../modules/ec2-instance"
  
  instance_name     = "prod-web-server-1"
  instance_type     = "t3.small"
  environment       = "prod"
  project           = "terraform-modules-lab"
  monitoring        = true
  root_volume_size  = 20
  root_volume_type  = "gp3"
  
  additional_tags = {
    Owner       = "Production Team"
    Cost        = "Production"
    Service     = "WebServer"
    Backup      = "daily"
  }
}

# Production Web Server 2 (for redundancy)
module "prod_web_server_2" {
  source = "../../modules/ec2-instance"
  
  instance_name     = "prod-web-server-2"
  instance_type     = "t3.small"
  environment       = "prod"
  project           = "terraform-modules-lab"
  monitoring        = true
  root_volume_size  = 20
  root_volume_type  = "gp3"
  
  additional_tags = {
    Owner       = "Production Team"
    Cost        = "Production"
    Service     = "WebServer"
    Backup      = "daily"
  }
}

# Production Database Server
module "prod_db_server" {
  source = "../../modules/ec2-instance"
  
  instance_name     = "prod-db-server"
  instance_type     = "t3.medium"
  environment       = "prod"
  project           = "terraform-modules-lab"
  monitoring        = true
  root_volume_size  = 50
  root_volume_type  = "gp3"
  
  user_data = <<-EOF
    #!/bin/bash
    yum update -y
    yum install -y mysql-server
    systemctl start mysqld
    systemctl enable mysqld
    
    # Configure MySQL for production
    mysql_secure_installation --use-default
    
    echo "Production database server initialized" > /var/log/init.log
  EOF
  
  additional_tags = {
    Owner       = "Production Team"
    Cost        = "Production"
    Service     = "Database"
    Backup      = "hourly"
    Critical    = "true"
  }
}
