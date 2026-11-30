
output "alb_security_group_id" {
  description = "ALB Security Group ID"
  value       = aws_security_group.alb.id
}

output "app_security_group_id" {
  description = "Application Security Group ID"
  value       = aws_security_group.app.id
}

output "jenkins_security_group_id" {
  description = "Jenkins Security Group ID"
  value       = aws_security_group.jenkins.id
}

output "monitoring_security_group_id" {
  description = "Monitoring Security Group ID"
  value       = aws_security_group.monitoring.id
}
