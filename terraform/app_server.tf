data "aws_ssm_parameter" "al2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

resource "aws_iam_role" "app_server" {
  name = "enterprise-devsecops-app-server"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "ssm" {
  role       = aws_iam_role.app_server.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "app_server" {
  name = "enterprise-devsecops-app-server"
  role = aws_iam_role.app_server.name
}

resource "aws_security_group" "demo" {
  name        = "enterprise-devsecops-demo-sg"
  description = "Demo server, administrator IP only"
  vpc_id      = module.vpc.vpc_id

  dynamic "ingress" {
    for_each = [8000, 9000, 9090, 3000]
    content {
      description = "Application port from administrator"
      from_port   = ingress.value
      to_port     = ingress.value
      protocol    = "tcp"
      cidr_blocks = [var.admin_cidr, "${aws_eip.app.public_ip}/32"]
    }
  }

  dynamic "egress" {
    for_each = [9000, 9090]
    content {
      description = "Server to its own public address"
      from_port   = egress.value
      to_port     = egress.value
      protocol    = "tcp"
      cidr_blocks = ["${aws_eip.app.public_ip}/32"]
    }
  }

  egress {
    description = "HTTP for Debian package updates"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    #trivy:ignore:AVD-AWS-0104
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "HTTPS for packages, images and APIs"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    #trivy:ignore:AVD-AWS-0104
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "app" {
  ami                         = data.aws_ssm_parameter.al2023.value
  instance_type               = "m7i-flex.large"
  subnet_id                   = module.vpc.public_subnet_ids[0]
  vpc_security_group_ids      = [aws_security_group.demo.id]
  iam_instance_profile        = aws_iam_instance_profile.app_server.name
  associate_public_ip_address = true

  metadata_options {
    http_tokens = "required"
  }

  root_block_device {
    volume_size = 40
    volume_type = "gp3"
    encrypted   = true
  }

  lifecycle {
    ignore_changes = [ami]
  }

  tags = {
    Name = "enterprise-devsecops-app"
  }
}

resource "aws_eip" "app" {
  domain   = "vpc"
}

output "app_server_ip" {
  value = aws_eip.app.public_ip
}

output "app_server_id" {
  value = aws_instance.app.id
}
resource "aws_eip_association" "app" {
  instance_id   = aws_instance.app.id
  allocation_id = aws_eip.app.id
}
