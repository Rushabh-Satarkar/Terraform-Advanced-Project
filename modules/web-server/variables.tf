variable "environment" {
  description = "Environment name (e.g. dev, prod)"
  type        = string
}

variable "ami_id" {
  description = "AMI ID to use for the instance"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t2.micro"
}

variable "allowed_cidr" {
  description = "CIDR block allowed to access the web server on port 80"
  type        = string
  default     = "0.0.0.0/0"
}
