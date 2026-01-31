# BASTION_SG CONFIG

resource "aws_security_group" "bastion_sg" {
  name        = "bastion_host"
  description = "Allow ssh from my personal ip address"
  vpc_id      = aws_vpc.example.id

  tags = {
    Name = "${var.project_name}-bastion-sg"
  }
}

resource "aws_vpc_security_group_ingress_rule" "bastion_in_ssh" {
  description = "allow only ssh trafic bastion host"

  security_group_id = aws_security_group.bastion_sg.id

  from_port   = var.ssh_port
  to_port     = var.ssh_port
  ip_protocol = "tcp"

  cidr_ipv4 = var.my_ip != "" ? var.my_ip : "0.0.0.0/0"
}

resource "aws_vpc_security_group_egress_rule" "bastion_out_ssh_web" {
  description = "allow ssh to web instances"

  security_group_id = aws_security_group.bastion_sg.id

  ip_protocol = "tcp"
  from_port   = var.ssh_port
  to_port     = var.ssh_port

  referenced_security_group_id = aws_security_group.web_sg.id
}

resource "aws_vpc_security_group_egress_rule" "bastion_out_ssh_db" {
  description = "allow ssh to db instances"

  security_group_id = aws_security_group.bastion_sg.id

  ip_protocol = "tcp"
  from_port   = var.ssh_port
  to_port     = var.ssh_port

  referenced_security_group_id = aws_security_group.db_sg.id
}

resource "aws_vpc_security_group_egress_rule" "bastion_out_https" {
  description = "allow outbound traffic for updates only to secure sites (443)"

  security_group_id = aws_security_group.bastion_sg.id

  ip_protocol = "tcp"
  from_port   = var.https_port
  to_port     = var.https_port
  cidr_ipv4   = "0.0.0.0/0"
}

# WEB_SG CONFIG

resource "aws_security_group" "web_sg" {
  name        = "web"
  description = "allow tcp traffic on port 80 and 443"
  vpc_id      = aws_vpc.example.id

  tags = {
    Name = "${var.project_name}-web-sg"
  }
}

resource "aws_vpc_security_group_ingress_rule" "web_in_http" {
  description = "allow inbound traffic from entire internet"

  security_group_id = aws_security_group.web_sg.id

  ip_protocol = "tcp"
  from_port   = var.http_port
  to_port     = var.http_port
  cidr_ipv4   = "0.0.0.0/0"
}

resource "aws_vpc_security_group_ingress_rule" "web_in_https" {
  description = "allow inbound traffic from sure internet"

  security_group_id = aws_security_group.web_sg.id

  ip_protocol = "tcp"
  from_port   = var.https_port
  to_port     = var.https_port
  cidr_ipv4   = "0.0.0.0/0"
}

resource "aws_vpc_security_group_ingress_rule" "web_in_ssh" {
  description = "allow ssh from only from bastion host"

  security_group_id = aws_security_group.web_sg.id

  ip_protocol = "tcp"
  from_port   = var.ssh_port
  to_port     = var.ssh_port

  referenced_security_group_id = aws_security_group.bastion_sg.id
}

resource "aws_vpc_security_group_egress_rule" "web_out_db" {
  description = "Allow outbound traffic to database"

  security_group_id = aws_security_group.web_sg.id

  ip_protocol = "tcp"
  from_port   = var.db_port
  to_port     = var.db_port

  referenced_security_group_id = aws_security_group.db_sg.id
}

resource "aws_vpc_security_group_egress_rule" "web_out_all_ports" {
  description = "Allow outbound traffic to the internet"

  security_group_id = aws_security_group.web_sg.id

  cidr_ipv4   = "0.0.0.0/0"
  ip_protocol = "-1"
}

# DB_SG CONFIG

resource "aws_security_group" "db_sg" {
  name        = "db_sg"
  description = "allow ssh from only bastion and connection from web"
  vpc_id      = aws_vpc.example.id

  tags = {
    Name = "${var.project_name}-db-sg"
  }
}

resource "aws_vpc_security_group_ingress_rule" "db_in_ssh" {
  description = "allow ssh from only from bastion host"

  security_group_id = aws_security_group.db_sg.id

  ip_protocol = "tcp"
  from_port   = var.ssh_port
  to_port     = var.ssh_port

  referenced_security_group_id = aws_security_group.bastion_sg.id
}

resource "aws_vpc_security_group_ingress_rule" "db_in_app" {
  description = "allow app connect to db"

  security_group_id = aws_security_group.db_sg.id

  ip_protocol = "tcp"
  from_port   = var.db_port
  to_port     = var.db_port

  referenced_security_group_id = aws_security_group.web_sg.id
}

# resource "aws_vpc_security_group_egress_rule" "db_egress" {
#   description = "allow db download updates from the internet"

#   security_group_id = aws_security_group.db_sg.id
#   cidr_ipv4         = "0.0.0.0/0"
#   ip_protocol       = "-1"
# }

resource "aws_vpc_security_group_egress_rule" "db_egress_https" {
  description = "allow db download updates from the internet via HTTPS"

  security_group_id = aws_security_group.db_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port         = var.https_port
  to_port           = var.https_port
}

resource "aws_vpc_security_group_egress_rule" "db_egress_http" {
  description = "allow db download updates from the internet via HTTP"

  security_group_id = aws_security_group.db_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port         = var.http_port
  to_port           = var.http_port
}