# Atelier Nord - Retail E-Commerce — AWS Architecture

> **Historical evidence:** the project infrastructure was decommissioned December 5, 2026. The storefront is offline. See the [teardown record](../documentation/08-teardown-2026-12-05.md).

## Deployed architecture — December 2, 2026

![Deployed AWS storefront architecture](retail-deployed-architecture.png)

- [Editable diagrams.net diagram](retail-deployed-architecture.drawio)
- [Scalable SVG](retail-deployed-architecture.svg)
- [PNG preview](retail-deployed-architecture.png)

This diagram reflects the historical `retail-ecommerce-personal/` configuration and observed deployment. It shows two Availability Zones, public ALB/NAT subnets, private EC2 storefront servers, regional WAF, ACM, S3 release storage, IAM, SSM, CloudWatch, and SNS. Dynadot supplies external DNS. CIDRs shown are Terraform defaults, not a fresh live subnet inventory. IAM is an account-level service shown in the operations panel for readability; connections to S3/SSM use NAT rather than VPC endpoints. Service associations are logical, not packet-routing hops.

Official icon source: [AWS Architecture Icons](https://aws.amazon.com/architecture/icons/), July 31, 2026 package. Selected original SVG assets are retained in `assets/aws/`. AWS icons and logo remain AWS trademarks and do not imply endorsement. Run `python3 architecture/build_diagram.py` from the project root to rebuild the SVG and diagrams.net source using these local assets.

The older diagrams and reference three-tier proposal below are retained as historical design material. The deployed static storefront has no RDS database, CloudFront distribution, Route 53 zone, or payment backend.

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
