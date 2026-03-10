# Data source to get the default VPC
data "aws_vpc" "default" {
  default = true
}

# Data source to get the first available subnet if none provided
data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

# Data source to get the latest Amazon Linux 2 AMI if none provided
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# Create a default security group if none provided
resource "aws_security_group" "default" {
  count       = length(var.security_group_ids) == 0 ? 1 : 0
  name        = "${var.instance_name}-sg"
  description = "Default security group for ${var.instance_name}"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "SSH access"
  }

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "HTTP access"
  }

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "HTTPS access"
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    description = "All outbound traffic"
  }

  tags = merge(
    {
      Name        = "${var.instance_name}-sg"
      Environment = var.environment
      Project     = var.project
      ManagedBy   = "terraform"
    },
    var.additional_tags
  )
}

# Local values for computed configurations
locals {
  subnet_id = var.subnet_id != "" ? var.subnet_id : data.aws_subnets.default.ids[0]
  ami_id    = var.ami_id != "" ? var.ami_id : data.aws_ami.amazon_linux.id
  security_group_ids = length(var.security_group_ids) > 0 ? var.security_group_ids : [aws_security_group.default[0].id]
  
  # Default user data script
  default_user_data = <<-EOF
    #!/bin/bash
    yum update -y
    yum install -y httpd
    systemctl start httpd
    systemctl enable httpd
    echo "<h1>Hello from ${var.instance_name}</h1>" > /var/www/html/index.html
    echo "<p>Environment: ${var.environment}</p>" >> /var/www/html/index.html
    echo "<p>Instance Type: ${var.instance_type}</p>" >> /var/www/html/index.html
  EOF
  
  user_data = var.user_data != "" ? var.user_data : local.default_user_data
}

# EC2 Instance resource
resource "aws_instance" "this" {
  ami                         = local.ami_id
  instance_type              = var.instance_type
  key_name                   = var.key_name != "" ? var.key_name : null
  subnet_id                  = local.subnet_id
  vpc_security_group_ids     = local.security_group_ids
  associate_public_ip_address = var.associate_public_ip
  user_data                  = base64encode(local.user_data)
  monitoring                 = var.monitoring

  root_block_device {
    volume_type = var.root_volume_type
    volume_size = var.root_volume_size
    encrypted   = true

    tags = merge(
      {
        Name        = "${var.instance_name}-root-volume"
        Environment = var.environment
        Project     = var.project
        ManagedBy   = "terraform"
      },
      var.additional_tags
    )
  }

  tags = merge(
    {
      Name        = var.instance_name
      Environment = var.environment
      Project     = var.project
      ManagedBy   = "terraform"
      ModuleType  = "ec2-instance"
    },
    var.additional_tags
  )

  lifecycle {
    create_before_destroy = true
  }
}

# Elastic IP (optional)
resource "aws_eip" "this" {
  count    = var.associate_public_ip ? 1 : 0
  instance = aws_instance.this.id
  domain   = "vpc"

  tags = merge(
    {
      Name        = "${var.instance_name}-eip"
      Environment = var.environment
      Project     = var.project
      ManagedBy   = "terraform"
    },
    var.additional_tags
  )

  depends_on = [aws_instance.this]
}
