variable "aws_region" {
  description = "AWS region for the DevSecOps lab"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Name of the DevSecOps lab"
  type        = string
  default     = "devsecops-lab"
}

variable "vpc_cidr" {
  description = "CIDR block for the new isolated VPC"
  type        = string
  default     = "10.20.0.0/16"
}

variable "availability_zones" {
  description = "Availability Zones used by the lab"
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b", "us-east-1c"]
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for public subnets"
  type        = list(string)
  default     = ["10.20.1.0/24", "10.20.2.0/24", "10.20.3.0/24"]
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks for private subnets"
  type        = list(string)
  default     = ["10.20.11.0/24", "10.20.12.0/24", "10.20.13.0/24"]
}
