
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  required_version = ">= 1.0"
}

variable "instance_type" {
  description = "EC2 instance type for Terraform learning"
  type        = string
  default     = "t3.micro"
}

provider "aws" {
  region  = "ap-southeast-1"
  profile = "terraform"
}

data "aws_caller_identity" "current" {}

output "aws_account_id" {
  value = data.aws_caller_identity.current.account_id
}

output "aws_identity_arn" {
  value = data.aws_caller_identity.current.arn
}

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

resource "aws_instance" "terraform_learning" {
  ami           = data.aws_ami.ubuntu.id
  instance_type = var.instance_type

  tags = {
    Name        = "terraform-learning-ec2"
    Environment = "learning"
    ManagedBy   = "Terraform"
  }
}

output "ec2_instance_type" {
  description = "The EC2 instance type"
  value       = aws_instance.terraform_learning.instance_type
}
