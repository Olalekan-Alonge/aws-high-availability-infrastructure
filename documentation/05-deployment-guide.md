# Atelier Nord - Retail E-Commerce — Deployment Guide

> **Historical project record:** the demonstration was decommissioned December 5, 2026. The storefront is offline and the AWS account remains open. See the [teardown record](08-teardown-2026-12-05.md). Runbooks apply only to a future authorized deployment; proposed extensions are not implemented features.

## 1. Introduction

This document describes the proposed deployment sequence for a highly available AWS retail e-commerce infrastructure.

The architecture uses two Availability Zones, public and private subnets, an Application Load Balancer, and an EC2 Auto Scaling Group.

## 2. Deployment Prerequisites

Before deployment, ensure you have:

- An active AWS account.
- Appropriate IAM permissions.
- An AWS Region selected.
- An application package or web application.
- A defined VPC and subnet addressing plan.
- An architecture diagram.
- An estimated deployment budget.

## 3. Deployment Sequence

### Step 1 — Create the VPC

1. Open the Amazon VPC console.
2. Create a new VPC.
3. Configure the selected IPv4 CIDR block.
4. Enable DNS resolution and DNS hostnames.
5. Record the VPC ID.

### Step 2 — Create Subnets

Create public and private subnets across two Availability Zones.

The proposed design includes:
- Public subnet A.
- Public subnet B.
- Private application subnet A.
- Private application subnet B.
- Optional private data subnets.

### Step 3 — Configure Internet Connectivity

1. Create an Internet Gateway.
2. Attach it to the VPC.
3. Create a public route table.
4. Add the default route to the Internet Gateway.
5. Associate the public subnets with the route table.

### Step 4 — Configure NAT Gateway

If private instances require outbound internet access:

1. Allocate Elastic IP addresses.
2. Create NAT Gateways in the public subnets.
3. Configure private route tables.
4. Route outbound internet traffic through the appropriate NAT Gateway.

For high availability, use a NAT Gateway in each Availability Zone.

### Step 5 — Configure Security Groups

Create the required Security Groups.

Application Load Balancer:
- Allow HTTPS traffic on TCP port 443.

EC2 instances:
- Allow application traffic only from the ALB Security Group.
- Restrict administrative access.

Database:
- If deployed, allow database traffic only from the authorized application Security Group.

### Step 6 — Prepare the EC2 Launch Template

1. Select an appropriate Amazon Machine Image (AMI).
2. Choose an EC2 instance type.
3. Configure the instance profile.
4. Select the EC2 Security Group.
5. Configure storage.
6. Add the application installation and startup instructions.
7. Create the launch template.

### Step 7 — Configure the Application Load Balancer

1. Create a target group.
2. Configure the application health check.
3. Create an internet-facing Application Load Balancer.
4. Select public subnets in both Availability Zones.
5. Configure the HTTPS listener.
6. Associate the target group.

### Step 8 — Create the Auto Scaling Group

1. Create an EC2 Auto Scaling Group.
2. Select the launch template.
3. Select private application subnets in both Availability Zones.
4. Attach the target group.
5. Configure minimum, desired, and maximum capacity.
6. Configure health checks.
7. Configure scaling policies.

### Step 9 — Deploy and Test the Application

1. Verify that EC2 instances launch successfully.
2. Confirm that instances register with the target group.
3. Check target health.
4. Access the application through the load balancer DNS name.
5. Confirm that the application loads correctly.

### Step 10 — Configure Monitoring

Configure Amazon CloudWatch as required.

Monitor:
- EC2 CPU utilization.
- Instance health.
- Application Load Balancer request metrics.
- Target response time.
- Auto Scaling activities.

## 4. Deployment Validation

Verify the following:

- VPC and subnet configuration.
- Internet connectivity.
- Private subnet routing.
- Security Group rules.
- Load balancer health checks.
- EC2 instance registration.
- Auto Scaling activities.
- Application accessibility.

## 5. Deployment Security

- Use IAM roles instead of embedded credentials.
- Restrict administrative access.
- Keep EC2 instances in private subnets.
- Enable HTTPS.
- Apply least-privilege permissions.
- Protect application and database resources.

## 6. Cost Considerations

Monitor the cost of:

- EC2 instances.
- Application Load Balancer.
- NAT Gateways and data processing.
- Elastic IP addresses where chargeable.
- EBS storage.
- CloudWatch monitoring.

## 7. Resource Cleanup

When the environment is no longer required:

1. Remove the Auto Scaling Group.
2. Delete the load balancer.
3. Delete unused target groups.
4. Terminate EC2 instances where appropriate.
5. Remove NAT Gateways.
6. Release unused Elastic IP addresses.
7. Remove unused route tables and subnets.
8. Detach and delete the Internet Gateway.
9. Delete the VPC after confirming that dependent resources are removed.

## 8. Implementation Status

This document is a reference deployment procedure, not an instruction to redeploy the working site. The active deployment uses `retail-ecommerce-personal/`. The four agreed operational tests and cleanup are complete as of December 2, 2026; the final Terraform plan reported no changes. See [recorded evidence](07-operational-guide.md#15-controlled-operational-tests--december-2-2026). No new apply is required by that result.

Each deployment activity must be supported by AWS console evidence, configuration records, or testing results before being marked as completed.
