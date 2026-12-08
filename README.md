# Atelier Nord — Highly Available E-Commerce Infrastructure on AWS

A completed AWS infrastructure project for the **Atelier Nord — Curated Essentials** demonstration storefront. Built with Terraform, the project demonstrates private EC2 hosting, multi-AZ networking, load balancing, automatic scale-out, HTTPS, WAF protection, monitoring and recovery of a storefront release.

**The storefront was live during implementation and testing.** Testing completed December 2, 2026. The infrastructure was decommissioned December 5 to stop project resource costs; the AWS account remains open. All screenshots below show the historical deployment.

## Architecture

![AWS retail storefront architecture](architecture/retail-deployed-architecture.png)

The deployment used two Availability Zones in Ohio (`us-east-2`), public ALB/NAT subnets and private application subnets. EC2 instances served the storefront behind an ALB. ACM supplied HTTPS, WAF protected requests, and CloudWatch/SNS provided monitoring and notifications. IAM roles and Systems Manager supported administration; S3 held the approved release. Dynadot provided DNS.

The storefront had demonstration checkout, without a payment backend or database. RDS, CloudFront and Route 53 were reference-design ideas, not implemented components.

## Implementation and evidence

The evidence is grouped below so the project can be reviewed on this page. Expand a section to see its screenshots. Capture dates vary; folder dates indicate collection, not necessarily capture. Account/resource identifiers remain visible, but credentials and private state are excluded.

<details>
<summary><strong>Storefront</strong></summary>

The deployed storefront and demonstration shopping cart.

![live storefront](screenshots/2026-12-04/02-live-storefront.jpg)

![shopping cart](screenshots/2026-12-04/03-shopping-cart.jpg)

</details>

<details>
<summary><strong>Networking and private compute</strong></summary>

Two-AZ networking and private servers. The NACL screenshot shows default allow-all IPv4 rules, not custom restrictive ACLs. Security-group summaries show entry counts, not full rule contents.

![vpc resource map](screenshots/2026-12-04/04-vpc-resource-map.jpg)

![private ec2 instance details](screenshots/2026-12-07-reviewed/02-private-ec2-instance-details.png)

![private subnet details](screenshots/2026-12-07-reviewed/04-private-subnet-details.png)

![default network acl rules](screenshots/2026-12-07-reviewed/05-default-network-acl-rules.png)

![alb security group summary](screenshots/2026-12-07-reviewed/06-alb-security-group-summary.png)

![web security group summary](screenshots/2026-12-07-reviewed/07-web-security-group-summary.png)

</details>

<details>
<summary><strong>Load balancing, HTTPS and DNS</strong></summary>

ALB configuration, healthy registered targets, issued certificate, HTTPS listener and DNS records. DNS fields can truncate long values visually.

![alb details](screenshots/2026-12-04/05a-alb-details.jpg)

![healthy targets](screenshots/2026-12-04/05b-healthy-targets.jpg)

![acm issued](screenshots/2026-12-04/06a-acm-issued.jpg)

![https listener](screenshots/2026-12-04/06b-https-listener.jpg)

![dynadot cname records](screenshots/2026-12-04/07b-dynadot-cname-records.jpg)

</details>

<details>
<summary><strong>WAF protection</strong></summary>

Managed rules and ALB association. The chart contains aggregate rule metrics; it is not a unique trace of the controlled blocked request.

![waf rules](screenshots/2026-12-04/08a-waf-rules.jpg)

![waf alb association](screenshots/2026-12-04/08b-waf-alb-association.jpg)

![waf managed rule metrics](screenshots/2026-12-04/09-waf-managed-rule-metrics.jpg)

</details>

<details>
<summary><strong>Scaling and capacity</strong></summary>

Activity history documents CPU-triggered scale-out from two to three instances. Cleanup back to two was manual. The low-CPU alarm is a scaling signal and does not itself prove automatic scale-in.

![cpu triggered scale out](screenshots/2026-12-04/10-cpu-triggered-scale-out.jpg)

![three instance test capacity](screenshots/2026-12-07-reviewed/01-three-instance-test-capacity.png)

![two instance baseline](screenshots/2026-12-04/11b-two-instance-baseline.jpg)

![ec2 cpu network credit metrics](screenshots/2026-12-07-reviewed/03-ec2-cpu-network-credit-metrics.png)

![low cpu target tracking alarm](screenshots/2026-12-07-reviewed/08-low-cpu-target-tracking-alarm.png)

</details>

<details>
<summary><strong>Monitoring and recovery</strong></summary>

CloudWatch alarms, actual ALB-error notification and recovery email. S3 restoration verified the approved HTML file and its served checksum on one server; this was not a full infrastructure disaster-recovery exercise.

![monitoring alarms](screenshots/2026-12-04/13-monitoring-alarms.jpg)

![alb error history graph](screenshots/2026-12-04/14a-alb-error-history-graph.jpg)

![threshold alarm email](screenshots/2026-12-04/14b-threshold-alarm-email.jpg)

![recovery email](screenshots/2026-12-04/15b-recovery-email.jpg)

![s3 restore success](screenshots/2026-12-04/12-s3-restore-success.jpg)

</details>

## Results

- **Scaling:** CPU-triggered automatic scale-out passed; the temporary instance was manually removed afterward.
- **WAF:** a controlled missing-User-Agent request returned 403 while a normal request returned 200, corroborated by rule metrics.
- **Recovery:** the approved S3 storefront release was restored on one server; file and served-response checksums matched.
- **Monitoring:** intentional ALB 503 responses crossed the alarm threshold, produced an email and were followed by automatic alarm recovery.
- **Terraform:** the December 2 post-test plan reported no changes. The later authorized teardown removed 44 resources; final state listed zero managed resources.

Automatic scale-in, AZ failure testing and full infrastructure recovery were not established by these exercises.

## Challenges and lessons

The main challenges were expired login sessions, infrastructure drift, failed server startup, a vCPU quota constraint, precise DNS validation and safe scaling-test cleanup. The project reinforced the need to review Terraform plans, verify replacement-server startup, use IAM roles, preserve independent release backups, distinguish notification testing from real fault detection, and verify cleanup against AWS inventories.

[Detailed challenges and lessons learned](documentation/09-challenges-and-lessons-learned.md)

## Cost and lifecycle

The historical two-server configuration was estimated at **US$129.50/month** under the documented assumptions, before credits, taxes and discounts. NAT gateway hours were the largest component. This is a planning estimate, not an invoice or a charge for the deleted deployment.

The storefront is now offline. Private recovery material was preserved before teardown. Shared resources were retained, and regional access restrictions prevented an account-wide zero-cost certification.

## Technical references

- [Terraform source](retail-ecommerce-personal/)
- [Operational procedures and test evidence](documentation/07-operational-guide.md)
- [Cost assumptions and calculations](cost-estimation/README.md)
- [Teardown and verification record](documentation/08-teardown-2026-12-05.md)
- [Editable architecture](architecture/retail-deployed-architecture.drawio)

Rebuilding requires a new reviewed deployment and resumes resource costs. Private state, variable files, saved plans and credentials are intentionally excluded from GitHub.
