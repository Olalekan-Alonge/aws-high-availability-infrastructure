# AWS Retail E-Commerce — Implementation Evidence

## 1. Purpose

This directory stores screenshots demonstrating the actual deployment, configuration, and testing of the AWS Retail E-Commerce infrastructure.

### Reviewed additions — December 7, 2026

[Eight curated infrastructure screenshots](2026-12-07-reviewed/README.md) add instance settings, metrics, subnet/NACL details, security-group summaries and scaling context. Sixteen submissions were reviewed; eight overlapping or weaker views were omitted. The gallery includes captions, evidence limits and all selection decisions. These are historical images: the deployment was removed December 5, 2026, and the AWS account remains open.

## 2. Screenshot Categories

| Category | Evidence Required |
|---|---|
| VPC Networking | VPC configuration and CIDR |
| Subnets | Public and private subnet configuration |
| Internet Connectivity | Internet Gateway and route tables |
| NAT Gateway | NAT deployment and routing |
| Security | Security Groups and Network ACLs |
| EC2 | Instance configuration and health |
| Load Balancing | Application Load Balancer |
| Target Groups | Target registration and health |
| Auto Scaling | Launch templates and scaling activities |
| Testing | Application accessibility and failover |
| Monitoring | CloudWatch metrics and alarms |

## 3. File Naming Convention

- 01-vpc-configuration.png
- 02-subnet-configuration.png
- 03-internet-gateway.png
- 04-route-tables.png
- 05-security-groups.png
- 06-ec2-instances.png
- 07-application-load-balancer.png
- 08-target-group-health.png
- 09-auto-scaling-configuration.png
- 10-scaling-validation.png
- 11-cloudwatch-monitoring.png

## 4. Evidence Requirements

- Screenshots must originate from the actual AWS environment.
- Each screenshot must demonstrate a specific configuration or test.
- Sensitive information must be masked.
- Screenshots must correspond to the Retail E-Commerce project.
- Proposed resources must not be presented as deployed resources.

## 5. Implementation Status

The four agreed tests are recorded in [Operational Guide section 15](../documentation/07-operational-guide.md#15-controlled-operational-tests--december-2-2026). A collection of 23 images and a validation report was assembled on December 4, 2026. Historical test timestamps remain visible; collection did not rerun failure tests or change AWS resources.

- [Evidence files, numbered 1–17](2026-12-04/)
- [HTML gallery](2026-12-04/index.html) — download and open locally; GitHub displays HTML source.
- [Download the gallery and evidence ZIP](retail-project-evidence-2026-12-04.zip)
- [Deployed architecture](../architecture/README.md)

The collection includes the storefront/cart, VPC map, ALB/targets, ACM/HTTPS, DNS, WAF, scaling activity, S3 restore, alarms, notification emails, and GitHub documentation. Item 16 is a report of successful December 4 Terraform validation and the separately labeled December 2 no-change plan, not a terminal screenshot. The original WAF HTTP 403 and plan terminal screenshots are unavailable. The WAF chart contains aggregate metrics, not a unique request trace. The captured capacity cleanup was manual; it does not demonstrate automatic scale-in. The restore evidence covers the storefront file, not a full infrastructure rebuild.

AWS account and resource identifiers remain visible in console evidence. Email screenshots exclude unsubscribe links and unrelated inbox content. Credentials, private keys, Terraform state, and local variable files are not included.
