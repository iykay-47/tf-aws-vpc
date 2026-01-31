# 1. Generate the private key using the TLS provider
resource "tls_private_key" "emage_tech_key" {
  algorithm = "RSA"
  rsa_bits  = 4096 # Use 4096 bits for enhanced security
}

# 2. Register the public key with AWS
resource "aws_key_pair" "emage_tech_key" {
  key_name   = "${(var.project_name)}-key"
  public_key = tls_private_key.emage_tech_key.public_key_openssh
}

# 3. Securely save the private key to a local file
resource "local_sensitive_file" "private_key_pem" {
  filename        = "${path.module}/emagetech-key.pem"
  content         = tls_private_key.emage_tech_key.private_key_pem
  file_permission = "0400" # Restricts access to the owner
}

resource "local_sensitive_file" "public_key" {
  filename = "${path.module}/emagetech-key.pub"
  content  = tls_private_key.emage_tech_key.public_key_openssh
}

resource "aws_instance" "web" {
  ami                    = data.aws_ami.ubuntu.id
  count                  = var.input_az ? length(var.az) : length(data.aws_availability_zones.azs.names)
  subnet_id              = aws_subnet.public[count.index].id
  instance_type          = var.instance_type
  key_name               = aws_key_pair.emage_tech_key.key_name
  vpc_security_group_ids = [aws_security_group.web_sg.id]

  tags = {
    Name = "${var.project_name}-web-${count.index + 1}"
  }

  depends_on = [aws_internet_gateway.public_igw]
}

resource "aws_instance" "bastion" {
  ami                    = data.aws_ami.ubuntu.id
  count                  = var.input_az ? length(var.az) : length(data.aws_availability_zones.azs.names)
  subnet_id              = aws_subnet.public[count.index].id
  instance_type          = var.instance_type
  key_name               = aws_key_pair.emage_tech_key.key_name
  vpc_security_group_ids = [aws_security_group.bastion_sg.id]

  tags = {
    Name = "${var.project_name}-bastion-${count.index + 1}"
  }

  depends_on = [aws_nat_gateway.public_ngw]
}

resource "aws_eip" "bastion_eip" {
  count    = var.input_az ? length(var.az) : length(data.aws_availability_zones.azs.names)
  instance = aws_instance.bastion[count.index].id
  domain   = "vpc"

  tags = {
    Name = "${var.project_name}-bastion-eip-${count.index + 1}"
  }
}

resource "aws_instance" "db" {
  ami                    = data.aws_ami.ubuntu.id
  count                  = var.input_az ? length(var.az) : length(data.aws_availability_zones.azs.names)
  subnet_id              = aws_subnet.private[count.index].id
  instance_type          = var.instance_type
  key_name               = aws_key_pair.emage_tech_key.key_name
  vpc_security_group_ids = [aws_security_group.db_sg.id]

  tags = {
    Name = "${var.project_name}-db-${count.index + 1}"
  }

  depends_on = [aws_nat_gateway.public_ngw]
}