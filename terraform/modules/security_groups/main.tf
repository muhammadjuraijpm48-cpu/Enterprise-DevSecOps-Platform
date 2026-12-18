data "aws_vpc" "selected" {
  id = var.vpc_id
}

resource "aws_security_group" "alb" {
  name        = "enterprise-devsecops-alb-sg"
  description = "Allow public HTTP and HTTPS traffic"
  vpc_id      = var.vpc_id

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTPS"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Forward traffic to application instances inside the VPC"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = [data.aws_vpc.selected.cidr_block]
  }

  tags = {
    Name = "enterprise-devsecops-alb-sg"
  }
}

resource "aws_security_group" "app" {
  name        = "enterprise-devsecops-app-sg"
  description = "Allow application traffic from ALB only"
  vpc_id      = var.vpc_id

  ingress {
    description     = "Application traffic from ALB"
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }

  # Accepted risk: HTTPS only, needed for image pulls and package updates.
  # Revisit when NAT or VPC endpoints replace direct internet access.
  egress {
    description = "HTTPS to the internet for image pulls and package updates"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    #trivy:ignore:AVD-AWS-0104
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "enterprise-devsecops-app-sg"
  }
}

resource "aws_security_group" "jenkins" {
  name        = "enterprise-devsecops-jenkins-sg"
  description = "Restricted Jenkins administrator access"
  vpc_id      = var.vpc_id

  ingress {
    description = "Jenkins web interface"
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = [var.admin_cidr]
  }

  ingress {
    description = "SSH administrator access"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.admin_cidr]
  }

  # Accepted risk: HTTPS only, needed for GitHub, Docker Hub and plugin updates.
  egress {
    description = "HTTPS to GitHub, Docker Hub and Jenkins plugin servers"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    #trivy:ignore:AVD-AWS-0104
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "enterprise-devsecops-jenkins-sg"
  }
}

resource "aws_security_group" "monitoring" {
  name        = "enterprise-devsecops-monitoring-sg"
  description = "Restricted Grafana administrator access"
  vpc_id      = var.vpc_id

  ingress {
    description = "Grafana dashboard"
    from_port   = 3000
    to_port     = 3000
    protocol    = "tcp"
    cidr_blocks = [var.admin_cidr]
  }

  # Accepted risk: HTTPS only, needed for image pulls and Grafana plugin updates.
  egress {
    description = "HTTPS to the internet for image pulls and plugin updates"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    #trivy:ignore:AVD-AWS-0104
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "enterprise-devsecops-monitoring-sg"
  }
}
