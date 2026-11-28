output "aws_account_identity" {
  description = "AWS account identity used by Terraform"
  value       = data.aws_caller_identity.current.arn
}
