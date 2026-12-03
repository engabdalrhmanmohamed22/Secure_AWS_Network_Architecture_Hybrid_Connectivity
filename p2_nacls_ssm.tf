# =============================================================================
# Person 2 — Network Security: Subnet NACLs & SSM IAM Instance Profile
# =============================================================================

# -----------------------------------------------------------------------------
# 1. Public Subnets NACL (ALB + NAT Gateway)
# -----------------------------------------------------------------------------

resource "aws_network_acl" "p2_public" {
  vpc_id = aws_vpc.main.id
  subnet_ids = [
    aws_subnet.public_1.id,
    aws_subnet.public_2.id,
  ]

  ingress {
    rule_no    = 100
    protocol   = "tcp"
    action     = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = 80
    to_port    = 80
  }

  ingress {
    rule_no    = 110
    protocol   = "tcp"
    action     = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = 443
    to_port    = 443
  }

  ingress {
    rule_no    = 120
    protocol   = "tcp"
    action     = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = 1024
    to_port    = 65535
  }

  egress {
    rule_no    = 100
    protocol   = "tcp"
    action     = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = 80
    to_port    = 80
  }

  egress {
    rule_no    = 110
    protocol   = "tcp"
    action     = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = 443
    to_port    = 443
  }

  egress {
    rule_no    = 120
    protocol   = "tcp"
    action     = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = 1024
    to_port    = 65535
  }

  tags = {
    Name  = "depi-team-1-public-nacl"
    Owner = "Person2"
  }
}

# -----------------------------------------------------------------------------
# 2. Private Subnets NACL (EC2 App + RDS + VPC Endpoints + TGW/Client VPN ENIs)
# -----------------------------------------------------------------------------

resource "aws_network_acl" "p2_private" {
  vpc_id = aws_vpc.main.id
  subnet_ids = [
    aws_subnet.private_1.id,
    aws_subnet.private_2.id,
  ]

  ingress {
    rule_no    = 100
    protocol   = "-1"
    action     = "allow"
    cidr_block = aws_vpc.main.cidr_block
    from_port  = 0
    to_port    = 0
  }

  ingress {
    rule_no    = 110
    protocol   = "-1"
    action     = "allow"
    cidr_block = var.p3_onprem_cidr
    from_port  = 0
    to_port    = 0
  }

  ingress {
    rule_no    = 120
    protocol   = "tcp"
    action     = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = 1024
    to_port    = 65535
  }

  egress {
    rule_no    = 100
    protocol   = "-1"
    action     = "allow"
    cidr_block = aws_vpc.main.cidr_block
    from_port  = 0
    to_port    = 0
  }

  egress {
    rule_no    = 110
    protocol   = "-1"
    action     = "allow"
    cidr_block = var.p3_onprem_cidr
    from_port  = 0
    to_port    = 0
  }

  egress {
    rule_no    = 120
    protocol   = "tcp"
    action     = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = 443
    to_port    = 443
  }

  egress {
    rule_no    = 130
    protocol   = "tcp"
    action     = "allow"
    cidr_block = "0.0.0.0/0"
    from_port  = 1024
    to_port    = 65535
  }

  tags = {
    Name  = "depi-team-1-private-nacl"
    Owner = "Person2"
  }
}

# -----------------------------------------------------------------------------
# 3. IAM Role & Instance Profile for Bastion-less SSM Session Manager Access
# -----------------------------------------------------------------------------

data "aws_iam_policy_document" "p2_ec2_assume_role" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "p2_ec2_ssm" {
  name               = "depi-team-1-ec2-ssm-role"
  assume_role_policy = data.aws_iam_policy_document.p2_ec2_assume_role.json

  tags = {
    Name  = "depi-team-1-ec2-ssm-role"
    Owner = "Person2"
  }
}

resource "aws_iam_role_policy_attachment" "p2_ec2_ssm_core" {
  role       = aws_iam_role.p2_ec2_ssm.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "p2_ec2_ssm" {
  name = "depi-team-1-ec2-ssm-profile"
  role = aws_iam_role.p2_ec2_ssm.name

  tags = {
    Name  = "depi-team-1-ec2-ssm-profile"
    Owner = "Person2"
  }
}
