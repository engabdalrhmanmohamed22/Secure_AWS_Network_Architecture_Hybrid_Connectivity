# =============================================================================
# Person 2 — Network Security: Security Groups (ALB, EC2 App, RDS, IR Isolation)
# Uses modern `aws_vpc_security_group_*_rule` resources (AWS Provider v6).
# Note: `aws_security_group.client_vpn` is defined in `p2_client_vpn_sg.tf`.
# =============================================================================

# -----------------------------------------------------------------------------
# 1. Application Load Balancer Security Group
# -----------------------------------------------------------------------------

resource "aws_security_group" "alb" {
  name        = "depi-team-1-alb-sg"
  description = "Allow public HTTP/HTTPS inbound and forward HTTP strictly to EC2 App SG"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name  = "depi-team-1-alb-sg"
    Owner = "Person2"
  }
}

resource "aws_vpc_security_group_ingress_rule" "alb_http_in" {
  security_group_id = aws_security_group.alb.id
  description       = "Allow inbound HTTP from internet"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "alb_https_in" {
  security_group_id = aws_security_group.alb.id
  description       = "Allow inbound HTTPS from internet"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "alb_to_ec2_http" {
  security_group_id            = aws_security_group.alb.id
  description                  = "Forward HTTP strictly to EC2 App SG"
  referenced_security_group_id = aws_security_group.ec2.id
  from_port                    = 80
  to_port                      = 80
  ip_protocol                  = "tcp"
}

# -----------------------------------------------------------------------------
# 2. EC2 Application Tier Security Group
# -----------------------------------------------------------------------------

resource "aws_security_group" "ec2" {
  name        = "depi-team-1-ec2-sg"
  description = "Least-privilege SG for private EC2 App tier"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name  = "depi-team-1-ec2-sg"
    Owner = "Person2"
  }
}

resource "aws_vpc_security_group_ingress_rule" "ec2_http_from_alb" {
  security_group_id            = aws_security_group.ec2.id
  description                  = "Allow HTTP from ALB SG"
  referenced_security_group_id = aws_security_group.alb.id
  from_port                    = 80
  to_port                      = 80
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "ec2_http_from_client_vpn" {
  security_group_id            = aws_security_group.ec2.id
  description                  = "Allow HTTP from AWS Client VPN SG"
  referenced_security_group_id = aws_security_group.client_vpn.id
  from_port                    = 80
  to_port                      = 80
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "ec2_icmp_from_client_vpn" {
  security_group_id            = aws_security_group.ec2.id
  description                  = "Allow ICMP ping from AWS Client VPN SG"
  referenced_security_group_id = aws_security_group.client_vpn.id
  from_port                    = -1
  to_port                      = -1
  ip_protocol                  = "icmp"
}

resource "aws_vpc_security_group_ingress_rule" "ec2_http_from_onprem" {
  security_group_id = aws_security_group.ec2.id
  description       = "Allow HTTP from On-Premises CIDR via Transit Gateway"
  cidr_ipv4         = var.p3_onprem_cidr
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "ec2_icmp_from_onprem" {
  security_group_id = aws_security_group.ec2.id
  description       = "Allow ICMP ping from On-Premises CIDR via Transit Gateway"
  cidr_ipv4         = var.p3_onprem_cidr
  from_port         = -1
  to_port           = -1
  ip_protocol       = "icmp"
}

resource "aws_vpc_security_group_egress_rule" "ec2_to_rds_mysql" {
  security_group_id            = aws_security_group.ec2.id
  description                  = "Allow MySQL outbound strictly to RDS SG"
  referenced_security_group_id = aws_security_group.rds.id
  from_port                    = 3306
  to_port                      = 3306
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "ec2_https_out" {
  security_group_id = aws_security_group.ec2.id
  description       = "Allow HTTPS outbound for package repos, NAT egress, and VPC Endpoints"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "ec2_to_onprem" {
  security_group_id = aws_security_group.ec2.id
  description       = "Allow outbound traffic to On-Premises CIDR via Transit Gateway"
  cidr_ipv4         = var.p3_onprem_cidr
  ip_protocol       = "-1"
}

# -----------------------------------------------------------------------------
# 3. RDS Database Tier Security Group
# -----------------------------------------------------------------------------

resource "aws_security_group" "rds" {
  name        = "depi-team-1-rds-sg"
  description = "Allow MySQL inbound strictly from EC2 App SG"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name  = "depi-team-1-rds-sg"
    Owner = "Person2"
  }
}

resource "aws_vpc_security_group_ingress_rule" "rds_mysql_from_ec2" {
  security_group_id            = aws_security_group.rds.id
  description                  = "Allow MySQL strictly from EC2 App SG"
  referenced_security_group_id = aws_security_group.ec2.id
  from_port                    = 3306
  to_port                      = 3306
  ip_protocol                  = "tcp"
}

# -----------------------------------------------------------------------------
# 4. Incident Response Quarantine Security Group (Zero Ingress / Zero Egress)
# -----------------------------------------------------------------------------

resource "aws_security_group" "ir_isolation" {
  name        = "depi-team-1-ir-isolation-sg"
  description = "Quarantine SG with zero ingress and zero egress rules for IR containment"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name    = "depi-team-1-ir-isolation-sg"
    Owner   = "Person2"
    Purpose = "IR-Containment"
  }
}
