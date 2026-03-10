# Test Environment Configuration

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
      Environment = "test"
      Project     = "terraform-modules-lab"
      ManagedBy   = "terraform"
    }
  }
}

# Test Web Server with custom configuration
module "test_web_server" {
  source = "../../modules/ec2-instance"
  
  instance_name     = "test-web-server"
  instance_type     = "t2.small"
  environment       = "test"
  project           = "terraform-modules-lab"
  monitoring        = false
  root_volume_size  = 15
  
  user_data = <<-EOF
    #!/bin/bash
    yum update -y
    yum install -y httpd php mysql
    systemctl start httpd
    systemctl enable httpd
    
    # Create a test page
    cat > /var/www/html/index.html << 'HTML'
    <!DOCTYPE html>
    <html>
    <head>
        <title>Test Environment</title>
        <style>
            body { font-family: Arial, sans-serif; margin: 40px; }
            .header { color: #ff6600; }
            .info { background-color: #f0f0f0; padding: 10px; margin: 10px 0; }
        </style>
    </head>
    <body>
        <h1 class="header">Test Environment Server</h1>
        <div class="info">
            <p><strong>Instance:</strong> test-web-server</p>
            <p><strong>Environment:</strong> test</p>
            <p><strong>Purpose:</strong> Testing and QA</p>
        </div>
        <p>This server is used for testing applications before production deployment.</p>
    </body>
    </html>
HTML
  EOF
  
  additional_tags = {
    Owner       = "QA Team"
    Cost        = "Testing"
    Service     = "WebServer"
    AutoShutdown = "true"
    TestType    = "integration"
  }
}

# Test Application Server
module "test_app_server" {
  source = "../../modules/ec2-instance"
  
  instance_name     = "test-app-server"
  instance_type     = "t2.micro"
  environment       = "test"
  project           = "terraform-modules-lab"
  monitoring        = false
  root_volume_size  = 12
  
  user_data = <<-EOF
    #!/bin/bash
    yum update -y
    yum install -y nodejs npm git
    
    # Create a simple Node.js application
    mkdir -p /opt/testapp
    cd /opt/testapp
    
    cat > package.json << 'JSON'
{
  "name": "test-app",
  "version": "1.0.0",
  "description": "Test application server",
  "main": "app.js",
  "scripts": {
    "start": "node app.js"
  }
}
JSON
    
    cat > app.js << 'JS'
const http = require('http');
const hostname = '0.0.0.0';
const port = 3000;

const server = http.createServer((req, res) => {
  res.statusCode = 200;
  res.setHeader('Content-Type', 'text/html');
  res.end(`
    <h1>Test Application Server</h1>
    <p>Environment: test</p>
    <p>Server: test-app-server</p>
    <p>Port: 3000</p>
    <p>Status: Running</p>
  `);
});

server.listen(port, hostname, () => {
  console.log('Test app server running at http://' + hostname + ':' + port + '/');
});
JS
    
    # Start the application
    npm install
    nohup npm start > /var/log/testapp.log 2>&1 &
  EOF
  
  additional_tags = {
    Owner       = "QA Team"
    Cost        = "Testing"
    Service     = "AppServer"
    AutoShutdown = "true"
    TestType    = "application"
  }
}
