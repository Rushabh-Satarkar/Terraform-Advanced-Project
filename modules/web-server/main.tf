resource "aws_security_group" "sg" {
  name        = "${var.environment}-web-sg"
  description = "Allow HTTP for ${var.environment}"

  tags = {
    Name        = "${var.environment}-web-sg"
    Environment = var.environment
  }
}

resource "aws_vpc_security_group_egress_rule" "egress" {
  security_group_id = aws_security_group.sg.id
  cidr_ipv4          = "0.0.0.0/0"
  ip_protocol        = "-1"
}

resource "aws_vpc_security_group_ingress_rule" "ingress" {
  security_group_id = aws_security_group.sg.id
  cidr_ipv4          = var.allowed_cidr
  from_port          = 80
  to_port            = 80
  ip_protocol        = "tcp"
}

resource "aws_instance" "web" {
  ami             = var.ami_id
  instance_type   = var.instance_type
  security_groups = [aws_security_group.sg.name]
  user_data       = file("${path.module}/userdata.sh")

  tags = {
    Name        = "${var.environment}-web-server"
    Environment = var.environment
  }
}
