# AWS Retail E-Commerce — Terraform Infrastructure

## 1. Project Overview

This directory contains the Infrastructure as Code (IaC) configuration for provisioning and managing the AWS Retail E-Commerce infrastructure using Terraform.

The objective is to create a reusable, scalable, secure and highly available AWS environment.

## 2. Infrastructure Components

- Amazon Virtual Private Cloud (VPC)
- Public and private subnets across two Availability Zones
- Internet Gateway
- NAT Gateway
- Route tables
- Security Groups
- Application Load Balancer
- EC2 Launch Template
- EC2 Auto Scaling Group
- Amazon CloudWatch

## 3. Terraform Project Structure

| File | Purpose |
|---|---|
| versions.tf | Terraform and provider version constraints |
| providers.tf | AWS provider configuration |
| main.tf | AWS resource definitions |
| variables.tf | Input variable declarations |
| outputs.tf | Deployment outputs |
| terraform.tfvars.example | Example variable values |

## 4. Deployment Workflow

1. Configure Terraform and AWS credentials securely.
2. Initialize Terraform.
3. Validate configuration.
4. Generate and review an execution plan.
5. Apply approved infrastructure changes.
6. Verify deployed AWS resources.
7. Record deployment evidence.
8. Destroy temporary resources when no longer required.

## 5. Security Practices

- Never commit AWS credentials or access keys.
- Exclude Terraform state files from Git.
- Do not commit sensitive variable values.
- Apply least-privilege IAM permissions.
- Protect Terraform state.
- Review execution plans before applying changes.

## 6. Implementation Status

This directory is reference configuration. The verified active deployment is in `../retail-ecommerce-personal/`; do not apply this sibling configuration as a continuation of that deployment. The four agreed tests and cleanup are complete, and the active configuration's December 2 final plan reported no changes. See [operational evidence](../documentation/07-operational-guide.md#15-controlled-operational-tests--december-2-2026).
