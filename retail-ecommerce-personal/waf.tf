resource "aws_wafv2_web_acl" "storefront" {
  name        = "${var.project_name}-web-acl"
  description = "Regional protection for the retail storefront ALB."
  scope       = "REGIONAL"
  tags        = local.common_tags

  default_action {
    allow {}
  }

  rule {
    name     = "AWSManagedRulesCommonRuleSet"
    priority = 10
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
      metric_name                = "retail-common-rules"
      sampled_requests_enabled   = false
    }
  }

  rule {
    name     = "AWSManagedRulesKnownBadInputsRuleSet"
    priority = 20
    override_action {
      none {}
    }
    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesKnownBadInputsRuleSet"
        vendor_name = "AWS"
      }
    }
    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "retail-known-bad-inputs"
      sampled_requests_enabled   = false
    }
  }

  rule {
    name     = "PerIPRateLimit"
    priority = 30
    action {
      block {}
    }
    statement {
      rate_based_statement {
        limit                 = var.waf_rate_limit
        aggregate_key_type    = "IP"
        evaluation_window_sec = 300
      }
    }
    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "retail-ip-rate-limit"
      sampled_requests_enabled   = false
    }
  }

  visibility_config {
    cloudwatch_metrics_enabled = true
    metric_name                = "retail-web-acl"
    sampled_requests_enabled   = false
  }
}

resource "aws_wafv2_web_acl_association" "storefront" {
  resource_arn = aws_lb.main.arn
  web_acl_arn  = aws_wafv2_web_acl.storefront.arn
}

output "waf_web_acl_arn" {
  value = aws_wafv2_web_acl.storefront.arn
}
