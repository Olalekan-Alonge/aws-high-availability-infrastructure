# Atelier Nord — Retail E-Commerce Infrastructure on AWS

## Project Overview

> **Historical project record:** the demonstration was decommissioned December 5, 2026. The storefront is offline and the AWS account remains open. See the [teardown record](08-teardown-2026-12-05.md). Runbooks apply only to a future authorized deployment; proposed extensions are not implemented features.

## 1. Business Background

Atelier Nord — Curated Essentials is the retail brand presented in this project's demonstration storefront. The project models its need for reliable, scalable and secure cloud infrastructure to serve an online product catalogue and demonstration shopping cart.

The business needs an infrastructure design that can accommodate changing customer traffic, maintain application availability, and support future growth.

## 2. Problem Statement

A traditional single-server deployment can create availability and performance limitations.

The proposed AWS infrastructure addresses these challenges through multi-Availability Zone deployment, load balancing, automatic scaling, and network segmentation.

## 3. Project Objectives

- Design a highly available AWS infrastructure.
- Distribute application traffic across multiple Availability Zones.
- Implement automatic horizontal scaling.
- Separate public-facing and private application resources.
- Apply secure network access controls.
- Establish infrastructure monitoring.
- Evaluate infrastructure costs.

## 4. Proposed AWS Services

| Service | Purpose |
|---|---|
| Amazon VPC | Network isolation |
| Public and private subnets | Network segmentation |
| Internet Gateway | Internet connectivity |
| NAT Gateway | Controlled outbound connectivity |
| Application Load Balancer | Application traffic distribution |
| Amazon EC2 | Application hosting |
| EC2 Auto Scaling | Automatic capacity management |
| AWS IAM | Identity and access control |
| Amazon CloudWatch | Monitoring and metrics |
| Amazon RDS | Proposed database tier |

## 5. High-Availability Design

The proposed architecture distributes application instances across two Availability Zones.

The Application Load Balancer routes incoming application traffic to healthy targets.

The Auto Scaling Group adjusts application capacity according to configured scaling policies.

## 6. Security Objectives

- Restrict direct internet access to application instances.
- Apply least-privilege access permissions.
- Configure Security Groups appropriately.
- Separate public and private network resources.
- Protect application and database communication.

## 7. Project Scope

### Included
- AWS network architecture
- Application hosting
- Load balancing
- Auto Scaling
- Security configuration
- Monitoring
- Testing and cost estimation

### Excluded from confirmed implementation
Amazon RDS, CloudFront, and Route 53 are not part of the confirmed deployment. AWS WAF and ACM were deployed; DNS is maintained at Dynadot. The storefront is a demonstration without real checkout/payment processing or a database tier.

## 8. Implementation Status

The deployed demonstration and four agreed operational tests are complete as recorded on December 2, 2026. See [the test register](06-testing-and-validation.md) and [operational evidence](07-operational-guide.md#15-controlled-operational-tests--december-2-2026). The reference architecture is broader than the implemented static storefront; proposed components must not be presented as deployed.
