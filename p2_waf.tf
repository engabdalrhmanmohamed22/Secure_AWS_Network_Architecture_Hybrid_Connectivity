# =============================================================================
# Person 2 — Network Security: Regional AWS WAFv2 Web ACL for Public ALB
# =============================================================================

resource "aws_wafv2_web_acl" "p2_alb_waf" {
  name        = "depi-team-1-alb-waf"
  description = "Regional WAFv2 protecting public ALB against floods, OWASP common attacks, and SQLi"
  scope       = "REGIONAL"

  default_action {
    allow {}
  }

  rule {
    name     = "RateLimitPerIP"
    priority = 1

    action {
      block {}
    }

    statement {
      rate_based_statement {
        limit              = 1000
        aggregate_key_type = "IP"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "depi-team-1-waf-rate-limit"
      sampled_requests_enabled   = true
    }
  }

  rule {
    name     = "AWSManagedRulesCommonRuleSet"
    priority = 2

    override_action {
      none {}
    }

    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesCommonRuleSet"
        vendor_name = "AWS"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "depi-team-1-waf-common-rules"
      sampled_requests_enabled   = true
    }
  }

  rule {
    name     = "AWSManagedRulesSQLiRuleSet"
    priority = 3

    override_action {
      none {}
    }

    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesSQLiRuleSet"
        vendor_name = "AWS"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "depi-team-1-waf-sqli-rules"
      sampled_requests_enabled   = true
    }
  }

  visibility_config {
    cloudwatch_metrics_enabled = true
    metric_name                = "depi-team-1-alb-waf"
    sampled_requests_enabled   = true
  }

  tags = {
    Name  = "depi-team-1-alb-waf"
    Owner = "Person2"
  }
}

resource "aws_wafv2_web_acl_association" "p2_alb_waf" {
  resource_arn = aws_lb.app.arn
  web_acl_arn  = aws_wafv2_web_acl.p2_alb_waf.arn
}
