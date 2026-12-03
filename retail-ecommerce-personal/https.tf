# DNS stays with the authoritative provider; Terraform outputs the CNAME to add.
resource "aws_acm_certificate" "storefront" {
  domain_name       = var.storefront_domain
  validation_method = "DNS"
  tags              = local.common_tags

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_acm_certificate_validation" "storefront" {
  count = var.enable_https ? 1 : 0

  certificate_arn = aws_acm_certificate.storefront.arn
  validation_record_fqdns = [
    for record in aws_acm_certificate.storefront.domain_validation_options : record.resource_record_name
  ]
}

resource "aws_lb_listener" "https" {
  count = var.enable_https ? 1 : 0

  load_balancer_arn = aws_lb.main.arn
  port              = 443
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-TLS13-1-2-2021-06"
  certificate_arn   = aws_acm_certificate_validation.storefront[0].certificate_arn

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.web.arn
  }
}

output "acm_dns_validation_records" {
  description = "Publish these CNAME records at the authoritative DNS provider and retain them for renewal."
  value = {
    for record in aws_acm_certificate.storefront.domain_validation_options : record.domain_name => {
      name  = record.resource_record_name
      type  = record.resource_record_type
      value = record.resource_record_value
    }
  }
}

output "storefront_dns_record" {
  description = "Publish this storefront CNAME after enabling HTTPS."
  value = {
    name  = var.storefront_domain
    type  = "CNAME"
    value = aws_lb.main.dns_name
  }
}

output "https_enabled" {
  value = var.enable_https
}
