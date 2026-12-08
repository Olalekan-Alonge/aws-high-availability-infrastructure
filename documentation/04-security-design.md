# Atelier Nord - Retail E-Commerce — Security Design

> **Historical project record:** the demonstration was decommissioned December 5, 2026. The storefront is offline and the AWS account remains open. See the [teardown record](08-teardown-2026-12-05.md). Runbooks apply only to a future authorized deployment; proposed extensions are not implemented features.

## 1. Security Architecture Overview

The proposed security architecture protects the retail e-commerce infrastructure through identity controls, network segmentation, access restrictions, and encryption.

## 2. AWS Identity and Access Management (IAM)

IAM controls access to AWS resources.

Security principles:

- Apply least-privilege permissions.
- Use IAM roles for EC2 applications.
- Avoid embedding long-term access keys in application code.
- Require Multi-Factor Authentication (MFA) for privileged human access.
- Review and remove unnecessary permissions.
- Use separate roles for administrative and application activities.

## 3. Application Load Balancer Security

The Application Load Balancer should:

- Accept HTTPS traffic on TCP port 443.
- Use an appropriate TLS certificate.
- Redirect HTTP traffic to HTTPS where configured.
- Forward requests only to registered healthy targets.
- Restrict access through its Security Group.

## 4. EC2 Security

EC2 instances should:

- Reside in private application subnets.
- Accept application traffic only from the ALB Security Group.
- Avoid direct public internet exposure.
- Receive operating system security updates.
- Use IAM instance profiles where AWS permissions are required.
- Restrict administrative access to approved management paths.

## 5. Security Groups

### ALB Security Group

- Allow inbound HTTPS (TCP 443) from approved client sources.
- Permit outbound traffic to the application target port.

### EC2 Security Group

- Allow inbound application traffic only from the ALB Security Group.
- Restrict administrative access.
- Avoid unrestricted inbound rules.

### Database Security Group

- Proposed database access should be limited to the application Security Group.
- Permit only the required database port.

## 6. Network Access Control Lists

Network Access Control Lists (Network ACLs) provide stateless subnet-level traffic filtering.

They should allow required application traffic and response traffic while denying unnecessary connections.

## 7. Encryption

### Encryption in Transit

- Use HTTPS with Transport Layer Security (TLS).
- Encrypt application traffic between clients and the load balancer.
- Use encrypted connections to databases where supported.

### Encryption at Rest

- Enable encryption for Amazon Elastic Block Store (EBS) volumes.
- Use AWS Key Management Service (KMS) where applicable.
- Encrypt database storage if Amazon RDS is deployed.

## 8. Secure Administrative Access

- Prefer AWS Systems Manager Session Manager for supported EC2 administration.
- Avoid exposing SSH or Remote Desktop Protocol (RDP) directly to the internet.
- Restrict privileged access.
- Review administrative activity.

## 9. Security Monitoring and Auditing

Proposed security monitoring services include:

- AWS CloudTrail for account activity.
- Amazon CloudWatch for infrastructure monitoring.
- AWS Config for resource configuration history.
- Amazon GuardDuty for threat detection.

Verify service deployment before reporting these controls as operational.

## 10. Security Best Practices

- Apply least privilege.
- Use Multi-Factor Authentication.
- Keep application servers patched.
- Protect credentials and secrets.
- Enable encryption.
- Restrict network access.
- Monitor security events.
- Review IAM permissions periodically.

## 11. Implementation Status

This document describes the security design and recommended controls. HTTPS/ACM and WAF are deployed. The agreed controlled WAF test passed on December 2, with a normal 200 response, missing-header 403, and rule-metric corroboration. All four agreed operational tests are complete; see [operational evidence and scope](07-operational-guide.md#15-controlled-operational-tests--december-2-2026). This is not a claim that every recommended security control has been audited.

The actual IAM policies, Security Groups, Network ACLs, encryption settings, certificates, and monitoring services must be verified against the deployed AWS environment before being classified as implemented.
