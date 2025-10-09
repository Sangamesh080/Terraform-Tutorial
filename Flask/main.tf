# Define the AWS provider configuration
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# 1. Data Source to find the latest Amazon Linux 2 AMI
data "aws_ami" "latest_amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = [var.ami_name_filter]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# 2. Security Group to allow SSH (22) and HTTP (80)
resource "aws_security_group" "web_sg" {
  name        = "flask-web-sg"
  description = "Allow SSH and HTTP traffic"

  # Ingress rule for SSH (Port 22) - Restrict this in a real scenario!
  ingress {
    description = "Allow SSH from anywhere"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Ingress rule for HTTP (Port 80) - Flask App
  ingress {
    description = "Allow HTTP from anywhere"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Egress rule (outbound traffic)
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1" # All protocols
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "flask-web-security-group"
  }
}

# 3. EC2 Instance to host the Flask App
resource "aws_instance" "flask_server" {
  ami           = data.aws_ami.latest_amazon_linux.id
  instance_type = var.instance_type
  key_name      = "default" # IMPORTANT: Change this to your actual SSH Key Pair name!
  vpc_security_group_ids = [aws_security_group.web_sg.id]

  # User data script to install Flask, create the app, and run it.
  user_data = <<-EOF
    #!/bin/bash
    
    # 1. Update system and install Python/pip
    yum update -y
    amazon-linux-extras install python3.8 -y
    pip3 install flask

    # 2. Create the Flask application file (/home/ec2-user/app.py)
    cat > /home/ec2-user/app.py << APP_EOF
from flask import Flask
import socket

app = Flask(__name__)

# Function to get instance metadata (private IP)
def get_private_ip():
    try:
        # Get the private IP dynamically
        return socket.gethostbyname(socket.gethostname())
    except Exception:
        return "Unknown"

@app.route('/')
def home():
    private_ip = get_private_ip()
    return f"""
    <!doctype html>
    <html lang="en">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Terraform & Flask Web App</title>
        <style>
            body {{ font-family: Inter, sans-serif; background-color: #f0f4f8; color: #1e293b; text-align: center; padding-top: 50px; }}
            .container {{ max-width: 600px; margin: auto; background: #ffffff; padding: 30px; border-radius: 12px; box-shadow: 0 10px 15px -3px rgba(0, 0, 0, 0.1), 0 4px 6px -2px rgba(0, 0, 0, 0.05); }}
            h1 {{ color: #0f172a; margin-bottom: 10px; }}
            p {{ color: #475569; font-size: 1.1em; }}
            .tag {{ display: inline-block; padding: 6px 12px; border-radius: 9999px; background-color: #3b82f6; color: white; font-weight: 600; margin-top: 15px; }}
        </style>
    </head>
    <body>
        <div class="container">
            <h1>Hello from Terraform and Flask!</h1>
            <p>This web application was fully provisioned, configured, and deployed using Infrastructure as Code (Terraform) on AWS.</p>
            <p>This message confirms the application is running on its own instance.</p>
            <p class="tag">Instance Private IP: {private_ip}</p>
        </div>
    </body>
    </html>
    """

if __name__ == '__main__':
    # Run on all interfaces (0.0.0.0) and default HTTP port 80
    app.run(host='0.0.0.0', port=80)
APP_EOF

    # 3. Run the Flask application in the background using nohup
    chown ec2-user:ec2-user /home/ec2-user/app.py
    # Execute the app as the ec2-user, send output to /dev/null, and detach
    sudo -u ec2-user nohup python3 /home/ec2-user/app.py > /dev/null 2>&1 &
    EOF

  tags = {
    Name = "Flask-Terraform-Server"
    Project = "HandsOnFlaskIaC"
  }
}
