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

This is a reference architecture. Individual services and configurations marked as proposed must be validated against the actual AWS deployment before being classified as implemented.
