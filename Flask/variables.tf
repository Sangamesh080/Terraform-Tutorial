variable "aws_region" {
  description = "The AWS region to deploy resources into."
  type        = string
  default     = "us-east-1" # N. Virginia
}

variable "instance_type" {
  description = "The type of EC2 instance to launch (e.g., t2.micro, t3.small)."
  type        = string
  default     = "t2.micro"
}

variable "ami_name_filter" {
  description = "The filter to find the latest Amazon Linux 2 AMI."
  type        = string
  default     = "amzn2-ami-hvm-*-x86_64-gp2"
}
