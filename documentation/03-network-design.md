# Atelier Nord - Retail E-Commerce — Network Design and Configuration

> **Historical project record:** the demonstration was decommissioned December 5, 2026. The storefront is offline and the AWS account remains open. See the [teardown record](08-teardown-2026-12-05.md). Runbooks apply only to a future authorized deployment; proposed extensions are not implemented features.

## 1. Network Architecture Overview

The proposed network architecture uses Amazon Virtual Private Cloud (VPC) to provide an isolated and controlled networking environment for the retail e-commerce application.

The design spans two Availability Zones and separates public-facing resources from private application resources.

## 2. VPC Design

**Proposed VPC CIDR:** 10.0.0.0/16

This address range provides sufficient private IP space for the proposed network.

## 3. IP Addressing and Subnet Allocation

The following is a proposed addressing plan, not a record of verified deployed subnet addresses.

| Availability Zone | Subnet | Proposed CIDR | Purpose |
|---|---|---|---|
| AZ A | Public subnet A | 10.0.1.0/24 | Public-facing resources |
| AZ A | Private application A | 10.0.11.0/24 | EC2 application servers |
| AZ A | Private data A | 10.0.21.0/24 | Proposed database tier |
| AZ B | Public subnet B | 10.0.2.0/24 | Public-facing resources |
| AZ B | Private application B | 10.0.12.0/24 | EC2 application servers |
| AZ B | Private data B | 10.0.22.0/24 | Proposed database tier |

## 4. Availability Zones

The architecture distributes application resources across two Availability Zones.

This design reduces dependency on a single Availability Zone and supports application availability during infrastructure disruptions.

## 5. Internet Gateway

The Internet Gateway provides internet connectivity for resources in public subnets through the appropriate public route table.

The Application Load Balancer receives external application traffic through the public-facing network.

## 6. NAT Gateway

NAT Gateway provides controlled outbound internet connectivity for resources in private subnets.

For a highly available design, a NAT Gateway can be deployed in each Availability Zone.

Private subnet route tables should direct outbound internet traffic to the NAT Gateway in the same Availability Zone where available.

NAT Gateway deployment must be verified before being classified as implemented.

## 7. Route Table Configuration

### Public Route Table

| Destination | Target |
|---|---|
| VPC CIDR | Local |
| 0.0.0.0/0 | Internet Gateway |

### Private Route Tables

| Destination | Target |
|---|---|
| VPC CIDR | Local |
| 0.0.0.0/0 | NAT Gateway, if configured |

## 8. Security Groups

### Application Load Balancer Security Group

- Allow inbound HTTPS traffic on TCP port 443.
- Restrict other inbound traffic unless required.

### EC2 Security Group

- Allow application traffic only from the Application Load Balancer security group.
- Do not expose application instances directly to the public internet.
- Restrict administrative access to approved management paths.

### Database Security Group

- Proposed database access only from authorized application resources.
- Restrict database ports to the required application security group.

## 9. Network Access Control Lists

Network Access Control Lists (Network ACLs) provide subnet-level traffic filtering.

The design should account for:
- Required inbound application traffic.
- Required outbound responses.
- Ephemeral ports for return traffic.
- Restriction of unnecessary network access.

## 10. Network Traffic Flow

1. Online shoppers initiate requests to the e-commerce application.
2. Requests reach the public-facing Application Load Balancer.
3. The load balancer forwards requests to healthy EC2 targets.
4. EC2 instances process application requests inside private subnets.
5. Authorized application resources communicate with the database tier, if implemented.
6. Private resources use NAT Gateway for permitted outbound internet connectivity, if configured.

## 11. Network Security Principles

- Network segmentation.
- Least-privilege network access.
- Restricted inbound connectivity.
- Private application hosting.
- Controlled outbound connectivity.
- Subnet-level and instance-level traffic filtering.

## 12. Implementation and Verification Status

This document describes the proposed network design, including addressing examples that are not a verified inventory. The deployed demonstration and four agreed tests are complete; see [operational evidence](07-operational-guide.md#15-controlled-operational-tests--december-2-2026). The historical VPC was `vpc-0a285d8db2339e7bb` in us-east-2; NAT gateways and public/private subnet resources were included in the final no-changes Terraform refresh.

The VPC CIDR, subnet CIDRs, route tables, NAT Gateway deployment, Security Groups and Network ACL rules must be compared with the actual AWS environment before being reported as deployed.

