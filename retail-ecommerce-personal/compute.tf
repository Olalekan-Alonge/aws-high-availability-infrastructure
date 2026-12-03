# Latest Amazon Linux 2023 AMI
data "aws_ami" "amazon_linux_2023" {
  most_recent = true
  owners      = ["137112412989"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# EC2 Launch Template
resource "aws_launch_template" "web" {
  name_prefix   = "${var.project_name}-web-"
  image_id      = "ami-07c7e8b60dec8165c"
  instance_type = "t3.micro"

  vpc_security_group_ids = [
    aws_security_group.web.id
  ]
  iam_instance_profile {
    name = aws_iam_instance_profile.ec2_ssm.name
  }

  depends_on = [aws_iam_role_policy.storefront_read]

  user_data = base64encode(<<-EOF
    #!/bin/bash
    set -euo pipefail

    dnf install -y httpd awscli-2
    install -d -m 755 /var/www/html

    tmp=$(mktemp /var/www/html/.storefront.XXXXXX)
    trap 'rm -f "$tmp"' EXIT

    downloaded=false
    for attempt in {1..12}; do
      if aws s3 cp \
        "s3://${local.storefront_bucket}/${local.storefront_key}" \
        "$tmp" \
        --region "${var.aws_region}" \
        --no-progress; then
        downloaded=true
        break
      fi
      sleep 5
    done

    if [ "$downloaded" != true ]; then
      echo "Storefront download failed" >&2
      exit 1
    fi

    printf '%s  %s\n' "${local.storefront_sha256}" "$tmp" | sha256sum -c -
    chmod 644 "$tmp"
    chown root:root "$tmp"
    mv -f "$tmp" /var/www/html/index.html
    trap - EXIT

    if command -v restorecon >/dev/null 2>&1; then
      restorecon /var/www/html/index.html
    fi

    systemctl enable --now httpd
  EOF
  )

  metadata_options {
    http_tokens = "required"
  }

  tag_specifications {
    resource_type = "instance"

    tags = merge(local.common_tags, {
      Name = "${var.project_name}-web-server"
    })
  }
}

# Auto Scaling Group
resource "aws_autoscaling_group" "web" {
  # Target tracking owns desired capacity after initial creation.
  lifecycle {
    ignore_changes = [desired_capacity]
  }

  name                = "${var.project_name}-asg"
  min_size            = 2
  desired_capacity    = 2
  max_size            = 3
  vpc_zone_identifier = aws_subnet.private[*].id

  target_group_arns = [
    aws_lb_target_group.web.arn
  ]

  health_check_type         = "ELB"
  health_check_grace_period = 180

  launch_template {
    id      = aws_launch_template.web.id
    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = "${var.project_name}-web-server"
    propagate_at_launch = true
  }
}
