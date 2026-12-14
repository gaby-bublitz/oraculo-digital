locals {
  name = "${var.project_name}-dev"

  tags = {
    Project     = var.project_name
    Environment = "dev"
    Team        = "Deployers"
    Group       = "02"
    ManagedBy   = "Terraform"
  }
}

data "aws_vpc" "existing" {
  id = var.vpc_id
}

resource "aws_internet_gateway" "dev" {
  vpc_id = data.aws_vpc.existing.id

  tags = merge(local.tags, {
    Name = "${local.name}-igw"
  })
}

resource "aws_subnet" "dev" {
  vpc_id                  = data.aws_vpc.existing.id
  cidr_block              = var.subnet_cidr
  availability_zone       = var.availability_zone
  map_public_ip_on_launch = false

  tags = merge(local.tags, {
    Name = "${local.name}-subnet"
  })
}

resource "aws_route_table" "dev" {
  vpc_id = data.aws_vpc.existing.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.dev.id
  }

  tags = merge(local.tags, {
    Name = "${local.name}-routes"
  })
}

resource "aws_route_table_association" "dev" {
  subnet_id      = aws_subnet.dev.id
  route_table_id = aws_route_table.dev.id
}

resource "aws_security_group" "dev" {
  dynamic "ingress" {
    for_each = var.enable_public_web ? toset([80, 443]) : toset([])

    content {
      description = "Oraculo Digital Web"
      from_port   = ingress.value
      to_port     = ingress.value
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    }
  }

  dynamic "ingress" {
    for_each = var.ssh_allowed_cidrs

    content {
      description = "SSH tunnel DEV - authorized IP"
      from_port   = 22
      to_port     = 22
      protocol    = "tcp"
      cidr_blocks = [ingress.value]
    }
  }

  name        = "${local.name}-sg"
  description = "Shared DEV - no public inbound"
  vpc_id      = data.aws_vpc.existing.id

  egress {
    description = "HTTPS outbound"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "HTTP package repositories"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(local.tags, {
    Name = "${local.name}-sg"
  })
}

resource "aws_instance" "dev" {
  credit_specification {
    cpu_credits = "standard"
  }

  ami                         = var.ami_id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.dev.id
  vpc_security_group_ids      = [aws_security_group.dev.id]
  associate_public_ip_address = true
  iam_instance_profile        = var.instance_profile

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 2
  }

  root_block_device {
    volume_type           = "gp3"
    volume_size           = var.volume_size
    encrypted             = true
    delete_on_termination = true
  }

  depends_on = [
    aws_route_table_association.dev
  ]

  tags = merge(local.tags, {
    Name = local.name
  })

  volume_tags = local.tags
}
