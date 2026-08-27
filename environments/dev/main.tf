provider "aws" {
  region = "us-east-1"
}

module "web_server" {
  source = "../../modules/web-server"

  environment    = "dev"
  ami_id         = var.ami_id
  instance_type  = "t2.micro"
  allowed_cidr   = "0.0.0.0/0"
}

output "instance_public_ip" {
  value       = module.web_server.public_ip
  description = "Public IP of the dev web server"
}
# testing CI/CD pipeline
# testing CI/CD pipeline
