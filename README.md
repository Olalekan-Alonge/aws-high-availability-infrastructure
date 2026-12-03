# aws-high-availability-infrastructure
Highly available, scalable and secure AWS cloud infrastructure using Amazon EC2, Application Load Balancer, Auto Scaling, multi-Availability Zone deployment and secure VPC networking.

## Verified project status — December 2, 2026

The deployed storefront demonstration and four agreed operational tests are complete. Site: [shop.lexyalonge.dev](https://shop.lexyalonge.dev/). Active Terraform configuration: `retail-ecommerce-personal/`, region `us-east-2`.

| Agreed test | Recorded outcome |
|---|---|
| CPU-triggered scaling | Automatic scale-out passed; temporary server manually removed; two healthy originals retained |
| Controlled WAF blocking | Missing-User-Agent request returned 403, corroborated by rule metrics; normal request returned 200 |
| Storefront recovery | Approved S3 release restored on one server; file and served-response checksums verified |
| Actual ALB-error detection | Intentional 503s triggered the alarm and email; automatic recovery to OK verified |

Temporary test resources were removed, original settings restored, and the final Terraform plan reported **No changes**. No additional apply is required by that result.

See the [test register](documentation/06-testing-and-validation.md) and [detailed operational evidence](documentation/07-operational-guide.md#15-controlled-operational-tests--december-2-2026). Automatic scale-in and full infrastructure disaster recovery are beyond these recorded exercises, not extra acceptance requirements. The storefront has demonstration checkout, with no payment backend or database tier. Design documents include proposed components and are not themselves deployment evidence.
