# Atelier Nord - Retail E-Commerce — Architecture Design

> **Historical project record:** the demonstration was decommissioned December 5, 2026. The storefront is offline and the AWS account remains open. See the [teardown record](08-teardown-2026-12-05.md). Runbooks apply only to a future authorized deployment; proposed extensions are not implemented features.

## 1. Architecture Overview

The proposed infrastructure uses a three-tier architecture deployed across two AWS Availability Zones to support availability, scalability, and network segmentation.

## 2. Architecture Components

### Presentation Tier
- Amazon Route 53 — DNS resolution (proposed).
- Amazon CloudFront — Content delivery (proposed).
- AWS WAF — Web application protection (implemented in the demonstration).
- Internet Gateway.
- Application Load Balancer.
- Public subnets.

### Application Tier
- Amazon EC2 instances.
- EC2 Auto Scaling Group.
- Private application subnets.
- NAT Gateways (implemented in the historical demonstration).
- Security Groups.

### Data Tier
- Amazon RDS (proposed).
- Private data subnets.
- Restricted database connectivity.

## 3. AWS Network Design

The proposed network includes:

- One Amazon Virtual Private Cloud (VPC).
- Two Availability Zones.
- Public and private subnets in each Availability Zone.
- Internet Gateway.
- Public and private route tables.
- Network Access Control Lists.
- Security Groups.

## 4. Application Traffic Flow

1. Online shoppers access the e-commerce application.
2. DNS resolution directs users to the application endpoint.
3. Internet traffic enters through the Internet Gateway.
4. The Application Load Balancer receives incoming application requests.
5. The target group distributes requests to healthy EC2 instances.
6. EC2 instances process application requests.
7. Database communication, if implemented, remains restricted to authorized application resources.

## 5. High Availability and Scalability

The design distributes application instances across two Availability Zones.

The Application Load Balancer routes requests to healthy targets.

The Auto Scaling Group adjusts EC2 capacity according to configured scaling policies.

## 6. Security Architecture

- Restrict direct internet access to EC2 instances.
- Allow application traffic from the ALB Security Group.
- Apply least-privilege IAM permissions.
- Separate public and private network resources.
- Restrict database access to authorized application resources.

## 7. Monitoring

The demonstration implemented CloudWatch metrics and alarms with SNS email notifications. See the operational guide for recorded configuration and tests.

## 8. Implementation Status

This document describes the reference architecture. The historical deployed stack included WAF, ACM, NAT gateways, CloudWatch, and SNS. DNS is maintained at Dynadot; RDS, CloudFront, and Route 53 were not part of the implemented demonstration. The four agreed operational tests are complete; see [section 15 of the operational guide](07-operational-guide.md#15-controlled-operational-tests--december-2-2026) for precise scope and evidence.

