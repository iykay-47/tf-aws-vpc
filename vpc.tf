# Create a VPC
resource "aws_vpc" "example" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    env  = "test"
    name = "Main"
  }
}

resource "aws_subnet" "public" {
  count                   = var.input_az ? length(var.az) : length(data.aws_availability_zones.azs.names)
  vpc_id                  = aws_vpc.example.id
  cidr_block              = cidrsubnet(aws_vpc.example.cidr_block, 8, count.index)
  availability_zone       = var.input_az ? var.az[count.index] : data.aws_availability_zones.azs.names[count.index]
  map_public_ip_on_launch = true

  tags = {
    Name = "${var.project_name}-public-subnet-${count.index + 1}"
  }

  depends_on = [aws_internet_gateway.public_igw]
}

resource "aws_subnet" "private" {
  vpc_id                  = aws_vpc.example.id
  count                   = var.input_az ? length(var.az) : length(data.aws_availability_zones.azs.names)
  cidr_block              = cidrsubnet(aws_vpc.example.cidr_block, 8, count.index + 20)
  availability_zone       = var.input_az ? var.az[count.index] : data.aws_availability_zones.azs.names[count.index]
  map_public_ip_on_launch = false

  tags = {
    Name = "${var.project_name}-private-subnet-${count.index + 1}"
  }
}

resource "aws_internet_gateway" "public_igw" {
  vpc_id = aws_vpc.example.id

  tags = {
    Name = "${var.project_name}-igw"
  }
}

resource "aws_eip" "nat_eip" {
  count  = var.input_az ? length(var.az) : length(data.aws_availability_zones.azs.names)
  domain = "vpc"

  tags = {
    Name = "${var.project_name}-nat-eip-${count.index + 1}"
  }

  depends_on = [aws_internet_gateway.public_igw]
}

resource "aws_nat_gateway" "public_ngw" {
  count         = var.input_az ? length(var.az) : length(data.aws_availability_zones.azs.names)
  subnet_id     = aws_subnet.public[count.index].id
  allocation_id = aws_eip.nat_eip[count.index].id

  tags = {
    Name = "${var.project_name}-nat-gateway-${count.index + 1}"
  }

  depends_on = [aws_internet_gateway.public_igw]
}

resource "aws_route_table" "public_rt" {
  count  = var.input_az ? length(var.az) : length(data.aws_availability_zones.azs.names)
  vpc_id = aws_vpc.example.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.public_igw.id
  }

  tags = {
    Name = "${var.project_name}-public-rt-${count.index + 1}"
  }
}

resource "aws_route_table_association" "web_rta" {
  count          = var.input_az ? length(var.az) : length(data.aws_availability_zones.azs.names)
  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public_rt[count.index].id
}

resource "aws_route_table" "private_rt" {
  count  = var.input_az ? length(var.az) : length(data.aws_availability_zones.azs.names)
  vpc_id = aws_vpc.example.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.public_ngw[count.index].id
  }

  tags = {
    Name = "${var.project_name}-private-rt-${count.index + 1}"
  }
}

resource "aws_route_table_association" "back_db_rta" {
  count          = var.input_az ? length(var.az) : length(data.aws_availability_zones.azs.names)
  subnet_id      = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.private_rt[count.index].id
}