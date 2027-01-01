
terraform {
  backend "s3" {
    bucket       = "terraform-learning-state-425989920225-ap-southeast-1"
    key          = "terraform-learning/terraform.tfstate"
    region       = "ap-southeast-1"
    encrypt      = true
    use_lockfile = true
  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  required_version = ">= 1.10"
}

provider "aws" {
  region = "ap-southeast-1"
}

# --------------------------------------------------
# AWS account information
# --------------------------------------------------

data "aws_caller_identity" "current" {}

output "aws_account_id" {
  description = "AWS account ID"
  value       = data.aws_caller_identity.current.account_id
}

output "aws_identity_arn" {
  description = "Current AWS identity ARN"
  value       = data.aws_caller_identity.current.arn
}

# --------------------------------------------------
# Latest Ubuntu 24.04 AMI
# --------------------------------------------------

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  dynamic "filter" {
    for_each = [
      {
        name   = "name"
        values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
      },
      {
        name   = "virtualization-type"
        values = ["hvm"]
      }
    ]

    content {
      name   = filter.value.name
      values = filter.value.values
    }
  }
}

# --------------------------------------------------
# AWS availability zones
# --------------------------------------------------

data "aws_availability_zones" "available" {
  state = "available"
}

# --------------------------------------------------
# EC2 instance module
# --------------------------------------------------

module "ec2" {
  source = "./modules/ec2"

  ami_id            = data.aws_ami.ubuntu.id
  instance_type     = var.instance_type
  subnet_id         = module.network.public_subnet_id
  security_group_id = module.network.security_group_id
  environment       = var.environment
}

# --------------------------------------------------
# Network module
# --------------------------------------------------

module "network" {
  source = "./modules/network"

  environment         = var.environment
  vpc_cidr            = "10.0.0.0/16"
  public_subnet_cidr  = "10.0.1.0/24"
  private_subnet_cidr = "10.0.2.0/24"
  availability_zone   = data.aws_availability_zones.available.names[0]
}

# --------------------------------------------------
# EC2 instance type variable and validation
# --------------------------------------------------

variable "instance_type" {
  description = "EC2 instance type for Terraform learning"
  type        = string
  default     = "t3.micro"

  validation {
    condition = contains(
      ["t3.micro", "t3.small", "t3.medium"],
      var.instance_type
    )

    error_message = "Instance type must be t3.micro, t3.small, or t3.medium."
  }
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "prod"], var.environment)
    error_message = "Environment must be dev or prod."
  }
}

# --------------------------------------------------
# Terraform locals
# --------------------------------------------------

locals {
  deployment_summary = {
    project     = "terraform-learning"
    environment = var.environment
    region      = "ap-southeast-1"
    instance    = var.instance_type
  }

  environment_upper  = upper(var.environment)
  environment_lower  = lower(var.environment)
  environment_length = length(var.environment)

  resource_name = join("-", [
    "terraform-learning",
    var.environment,
    "ec2"
  ])

  instance_size_label = var.environment == "prod" ? "Production Size" : "Development Size"
}

# --------------------------------------------------
# Network outputs
# --------------------------------------------------

output "vpc_id" {
  description = "ID of the learning VPC"
  value       = module.network.vpc_id
}

output "public_subnet_id" {
  description = "ID of the public subnet"
  value       = module.network.public_subnet_id
}

output "private_subnet_id" {
  description = "ID of the private subnet"
  value       = module.network.private_subnet_id
}

output "web_security_group_id" {
  description = "ID of the web security group"
  value       = module.network.security_group_id
}

# --------------------------------------------------
# EC2 outputs
# --------------------------------------------------

output "ec2_instance_id" {
  description = "EC2 instance ID"
  value       = module.ec2.instance_id
}

output "ec2_instance_type" {
  description = "EC2 instance type"
  value       = module.ec2.instance_type
}

# --------------------------------------------------
# Lesson 16: Deployment summary
# --------------------------------------------------

output "deployment_summary" {
  description = "Summary of the Terraform deployment configuration"
  value       = local.deployment_summary
}

# --------------------------------------------------
# Lesson 17: Terraform function outputs
# --------------------------------------------------

output "environment_upper" {
  description = "Environment name in uppercase"
  value       = local.environment_upper
}

output "environment_lower" {
  description = "Environment name in lowercase"
  value       = local.environment_lower
}

output "environment_length" {
  description = "Number of characters in the environment name"
  value       = local.environment_length
}

output "resource_name" {
  description = "Generated resource name"
  value       = local.resource_name
}

# --------------------------------------------------
# Lesson 17: Conditional expression output
# --------------------------------------------------

output "instance_size_label" {
  description = "Human-readable instance size based on environment"
  value       = local.instance_size_label
}
