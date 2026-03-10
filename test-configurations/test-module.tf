# Comprehensive Module Testing Configuration

terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

# Test 1: Minimal configuration (using defaults)
module "test_minimal" {
  source = "../modules/ec2-instance"
  
  instance_name = "test-minimal"
  environment   = "test"
}

# Test 2: Custom instance type and size
module "test_custom_size" {
  source = "../modules/ec2-instance"
  
  instance_name    = "test-custom-size"
  instance_type    = "t3.medium"
  root_volume_size = 30
  environment      = "test"
  monitoring       = true
}

# Test 3: Custom user data script
module "test_custom_userdata" {
  source = "../modules/ec2-instance"
  
  instance_name = "test-custom-userdata"
  instance_type = "t2.small"
  environment   = "test"
  
  user_data = <<-EOF
    #!/bin/bash
    yum update -y
    yum install -y docker
    systemctl start docker
    systemctl enable docker
    usermod -a -G docker ec2-user
    
    # Run a simple nginx container
    docker run -d -p 80:80 --name test-nginx nginx:alpine
    
    echo "Docker and Nginx container deployed" > /var/log/custom-init.log
  EOF
  
  additional_tags = {
    TestType = "custom-userdata"
    Service  = "docker"
  }
}

# Test 4: Different volume types and encryption
module "test_storage_options" {
  source = "../modules/ec2-instance"
  
  instance_name    = "test-storage"
  instance_type    = "t3.small"
  root_volume_size = 25
  root_volume_type = "gp3"
  environment      = "test"
  
  additional_tags = {
    TestType = "storage-options"
    Storage  = "gp3-encrypted"
  }
}
