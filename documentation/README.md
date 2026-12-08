# AWS Retail E-Commerce Infrastructure Documentation

Technical documentation for the design, deployment, security, testing, and operation of a highly available AWS retail e-commerce infrastructure.

## Project Documentation

| Document | Description |
|---|---|
| [01 — Project Overview](01-project-overview.md) | Business requirements and project objectives |
| [02 — Architecture Design](02-architecture-design.md) | Three-tier AWS architecture |
| [03 — Network Design](03-network-design.md) | VPC, subnets, routing and connectivity |
| [04 — Security Design](04-security-design.md) | IAM, Security Groups and encryption |
| [05 — Deployment Guide](05-deployment-guide.md) | Infrastructure deployment sequence |
| [06 — Testing and Validation](06-testing-and-validation.md) | Availability, scalability and security tests |
| [07 — Operational Guide](07-operational-guide.md) | Monitoring and troubleshooting |
| [09 — Challenges and Lessons Learned](09-challenges-and-lessons-learned.md) | Implementation challenges, potential risks, mitigations and 25 key lessons |
| [Reviewed Screenshot Evidence](../screenshots/2026-12-07-reviewed/README.md) | Eight selected historical screenshots with captions, limits and duplicate-review decisions |

## Project Objectives

- High availability across two Availability Zones.
- Horizontal application scalability.
- Secure network segmentation.
- Controlled application access.
- Infrastructure monitoring.
- Operational reliability.

## Implementation Status

The deployed demonstration and four agreed operational tests are complete as of December 2, 2026. The [results register](06-testing-and-validation.md) summarizes outcomes; [Operational Guide section 15](07-operational-guide.md#15-controlled-operational-tests--december-2-2026) records evidence, scope, cleanup, and the final no-changes Terraform plan. Capacity reduction was manual and recovery covered the storefront file. Broader reference-design scenarios are not additional completion requirements.

