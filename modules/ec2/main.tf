
variable "ami_id" {
  description = "Ubuntu AMI ID for the EC2 instance"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
}

resource "aws_instance" "this" {
  ami           = var.ami_id
  instance_type = var.instance_type

  tags = {
    Name        = "terraform-learning-ec2"
    Environment = "learning"
    ManagedBy   = "Terraform"
  }
}

output "instance_id" {
  description = "ID of the EC2 instance"
  value       = aws_instance.this.id
}

output "instance_type" {
  description = "EC2 instance type"
  value       = aws_instance.this.instance_type
}
