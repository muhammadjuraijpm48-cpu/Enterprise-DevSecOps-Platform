
data "aws_caller_identity" "current" {}

module "vpc" {
  source = "./modules/vpc"

  project_name = "enterprise-devsecops"
  vpc_cidr     = "10.0.0.0/16"

  availability_zones = [
    "us-east-1a",
    "us-east-1b"
  ]
}

module "security_groups" {
  source = "./modules/security_groups"

  vpc_id     = module.vpc.vpc_id
  admin_cidr = var.admin_cidr
}
