variable "alert_email" {
  description = "Optional SNS email recipient. Empty means console-only operational alarms. The recipient must confirm the subscription."
  type        = string
  default     = ""

  validation {
    condition     = var.alert_email == "" || can(regex("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$", var.alert_email))
    error_message = "Provide an email address or leave alert_email empty."
  }
}

resource "aws_autoscaling_policy" "web_cpu" {
  name                      = "${var.project_name}-cpu-target"
  autoscaling_group_name    = aws_autoscaling_group.web.name
  policy_type               = "TargetTrackingScaling"
  estimated_instance_warmup = 300

  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }
    target_value     = 60
    disable_scale_in = false
  }
}

resource "aws_sns_topic" "operations" {
  count = var.alert_email == "" ? 0 : 1
  name  = "${var.project_name}-operations"
  tags  = local.common_tags
}

resource "aws_sns_topic_subscription" "operations_email" {
  count     = var.alert_email == "" ? 0 : 1
  topic_arn = aws_sns_topic.operations[0].arn
  protocol  = "email"
  endpoint  = var.alert_email
}

locals {
  operational_alarm_actions = aws_sns_topic.operations[*].arn
  storefront_alarm_definitions = {
    healthy_targets = {
      metric      = "HealthyHostCount"
      statistic   = "Minimum"
      comparison  = "LessThanThreshold"
      threshold   = 2
      missing     = "breaching"
      description = "Fewer than two healthy targets in two of three one-minute periods, or missing health data. Check target health and ASG activities."
      dimensions = {
        LoadBalancer = aws_lb.main.arn_suffix
        TargetGroup  = aws_lb_target_group.web.arn_suffix
      }
    }
    alb_errors = {
      metric      = "HTTPCode_ELB_5XX_Count"
      statistic   = "Sum"
      comparison  = "GreaterThanOrEqualToThreshold"
      threshold   = 5
      missing     = "notBreaching"
      description = "At least five ALB-generated 5xx responses per minute in two of three periods. Inspect target connectivity and ALB health."
      dimensions = {
        LoadBalancer = aws_lb.main.arn_suffix
      }
    }
    application_errors = {
      metric      = "HTTPCode_Target_5XX_Count"
      statistic   = "Sum"
      comparison  = "GreaterThanOrEqualToThreshold"
      threshold   = 5
      missing     = "notBreaching"
      description = "At least five target-generated 5xx responses per minute in two of three periods. Inspect Apache/application logs."
      dimensions = {
        LoadBalancer = aws_lb.main.arn_suffix
        TargetGroup  = aws_lb_target_group.web.arn_suffix
      }
    }
  }
}

resource "aws_cloudwatch_metric_alarm" "storefront" {
  for_each = local.storefront_alarm_definitions

  alarm_name          = "${var.project_name}-${each.key}"
  alarm_description   = each.value.description
  namespace           = "AWS/ApplicationELB"
  metric_name         = each.value.metric
  statistic           = each.value.statistic
  comparison_operator = each.value.comparison
  threshold           = each.value.threshold
  period              = 60
  evaluation_periods  = 3
  datapoints_to_alarm = 2
  treat_missing_data  = each.value.missing
  dimensions          = each.value.dimensions
  alarm_actions       = local.operational_alarm_actions
  ok_actions          = local.operational_alarm_actions
  tags                = local.common_tags
}
