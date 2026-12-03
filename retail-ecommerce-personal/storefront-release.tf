locals {
  storefront_bucket = "lambdaweb-23f2db1fe5-us-east-2"
  storefront_sha256 = "25caeb8b2dae93527d440bf7a2cc40900a9c7b2081371036cb7a4620dfeff5ac"
  storefront_key    = "retail-storefront/releases/${local.storefront_sha256}/index.html"
}

resource "aws_iam_role_policy" "storefront_read" {
  name = "${var.project_name}-storefront-read"
  role = aws_iam_role.ec2_ssm.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["s3:GetObject"]
      Resource = "arn:aws:s3:::${local.storefront_bucket}/${local.storefront_key}"
    }]
  })
}
