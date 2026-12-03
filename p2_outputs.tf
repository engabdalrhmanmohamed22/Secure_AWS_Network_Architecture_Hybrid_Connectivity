# =============================================================================
# Person 2 — Network Security Outputs
# =============================================================================

output "p2_alb_security_group_id" {
  description = "Security Group ID of the public Application Load Balancer."
  value       = aws_security_group.alb.id
}

output "p2_ec2_security_group_id" {
  description = "Security Group ID of the private EC2 application tier."
  value       = aws_security_group.ec2.id
}

output "p2_rds_security_group_id" {
  description = "Security Group ID of the private RDS MySQL database."
  value       = aws_security_group.rds.id
}

output "p2_client_vpn_security_group_id" {
  description = "Security Group ID applied to the AWS Client VPN Endpoint."
  value       = aws_security_group.client_vpn.id
}

output "p2_ir_isolation_security_group_id" {
  description = "Quarantine Security Group ID (zero ingress/egress) for IR containment."
  value       = aws_security_group.ir_isolation.id
}

output "p2_ec2_ssm_instance_profile" {
  description = "IAM Instance Profile name granting SSM Session Manager access to EC2 instances."
  value       = aws_iam_instance_profile.p2_ec2_ssm.name
}

output "p2_waf_web_acl_arn" {
  description = "ARN of the regional AWS WAFv2 Web ACL attached to the public ALB."
  value       = aws_wafv2_web_acl.p2_alb_waf.arn
}
