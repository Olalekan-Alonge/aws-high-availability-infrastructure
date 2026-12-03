# AWS Retail E-Commerce Architecture

## Project Overview

This directory contains the architecture design for a highly available, scalable, and secure AWS retail e-commerce infrastructure.

The proposed architecture uses a three-tier design across two Availability Zones to improve application availability, scalability, and network isolation.

## Architecture Layers

### Tier 1 — Presentation Layer
- Amazon Route 53
- Amazon CloudFront
- AWS Web Application Firewall (WAF)
- Internet Gateway
- Application Load Balancer
- Public subnets

### Tier 2 — Application Layer
- Amazon EC2
- EC2 Auto Scaling Group
- Private application subnets
- NAT Gateway
- Security Groups

### Tier 3 — Data Layer
- Amazon Relational Database Service (RDS)
- Private data subnets
- Database access restrictions

## Network Architecture

- Amazon Virtual Private Cloud (VPC)
- Two Availability Zones
- Public and private subnets
- Public and private route tables
- Internet Gateway
- NAT Gateways (proposed)
- Network Access Control Lists (Network ACLs)

## Monitoring and Security

- AWS Identity and Access Management (IAM)
- Amazon CloudWatch
- Security Groups
- Network segmentation

## Architecture Files

| File | Description |
|---|---|
| retail-ecommerce-three-tier-aws-architecture.drawio | Editable architecture diagram |
| retail-ecommerce-three-tier-aws-architecture.png | Architecture preview |

## Design Objectives

- High availability
- Horizontal scalability
- Network security
- Fault tolerance
- Infrastructure monitoring
- Cost optimization

## Implementation Status

This remains a reference architecture. The deployed storefront and four agreed operational tests are complete as of December 2, 2026; see [verified scope and evidence](../documentation/07-operational-guide.md#15-controlled-operational-tests--december-2-2026). The deployed stack includes ALB, EC2 Auto Scaling, NAT gateways, ACM, WAF, CloudWatch, and SNS in us-east-2, with DNS at Dynadot and an S3 release object. RDS, CloudFront, and Route 53 are not confirmed deployed components. Broader design scenarios are not outstanding acceptance requirements for the completed tests.
