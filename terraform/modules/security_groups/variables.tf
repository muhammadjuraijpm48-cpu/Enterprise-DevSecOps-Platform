variable "vpc_id" {
  description = "VPC ID for security groups"
  type        = string
}

variable "admin_cidr" {
  description = "Administrator public IP in CIDR format"
  type        = string
}
