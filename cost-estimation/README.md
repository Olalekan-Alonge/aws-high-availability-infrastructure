# AWS Infrastructure Cost Estimate

**December 5 teardown update:** the modeled infrastructure has now been removed. The figures below describe the historical deployed configuration and the approximate cost of rebuilding it, not ongoing charges for those deleted resources. See the [teardown verification](../documentation/08-teardown-2026-12-05.md). Account-wide zero cost is not certified; shared resources remain and cross-region inspection was restricted.

**Planning estimate: US$129.50/month, or US$1,554.06/year**, for the two-server retail demonstration in **US East (Ohio), `us-east-2`**. Prepared December 5, 2026. This is an On-Demand model at 730 hours/month, before tax, credits, discounts and applicable free allowances—not an AWS invoice or a spending cap.

The estimate combines repository configuration with explicit storage and traffic assumptions. It does not claim every quantity was measured in the live account. No AWS resources were changed to prepare this report.

## Resource-level breakdown

| Component | Monthly quantity and rate (USD) | Monthly cost |
| --- | --- | ---: |
| EC2 Linux On-Demand | 2 × 730 hours × $0.0104/hour, `t3.micro` | $15.18400 |
| EBS gp3 root volumes | Assumed 2 × 8 GB × $0.08/GB-month | $1.28000 |
| Zonal NAT gateways | 2 × 730 hours × $0.045/hour | $65.70000 |
| NAT data processing | Assumed 10 GB total × $0.045/GB | $0.45000 |
| Application Load Balancer | 1 × 730 hours × $0.0225/hour | $16.42500 |
| ALB capacity | Allowance of 1 average LCU × 730 hours × $0.008 | $5.84000 |
| Public IPv4 | Baseline 4 addresses × 730 hours × $0.005/hour | $14.60000 |
| AWS WAF | 1 ACL ($5) + 2 managed-group references ($2) + 1 rate rule ($1) + 1 million requests ($0.60) | $8.60000 |
| CloudWatch alarms | Gross allowance: 5 standard alarm metrics × $0.10/month | $0.50000 |
| S3 release storage and requests | Assumed 1 GB Standard ($0.023), 1,000 GET ($0.0004), 100 PUT ($0.0005) | $0.02390 |
| SNS | Assumed 100 publish requests ($0.00005) + 100 email deliveries ($0.002) | $0.00205 |
| Internet data transfer out | Assumed 10 GB × $0.09/GB, before shared free allowance | $0.90000 |
| **Total before rounding** | | **$129.50495** |
| **Monthly planning total** | | **$129.50** |

Extra decimals make the arithmetic reproducible. Annual cost uses the unrounded monthly model. See [machine-readable inputs](estimate.json) and the [local calculation script](calculate.py).

## Configuration evidence and assumptions

- [Compute](../retail-ecommerce-personal/compute.tf): two `t3.micro` servers at baseline; Auto Scaling minimum 2 and maximum 3. No surplus CPU-credit charges are assumed.
- **Root disks are an assumption:** Terraform does not explicitly set their size/type. Verify the assumed 8 GB gp3 per server against actual volumes before using this as a billing forecast. Each extra gp3 GB adds $0.08/month at the modeled rate; provisioned performance above the included baseline costs extra.
- [Network](../retail-ecommerce-personal/main.tf): two zonal NAT gateways and an internet-facing ALB across two Availability Zones. Four public addresses means two NAT Elastic IP addresses plus two ALB addresses; ALB scaling can require more. EC2 instances are private.
- **Traffic is budgeted, not measured:** 5 GB NAT processing per gateway, one million WAF requests, 10 GB internet egress and 1 average ALB LCU. These are independent allowances. The LCU allowance is conservative, not a prediction of 730 GB of actual traffic. AWS charges the greatest applicable LCU dimension per hour.
- [WAF](../retail-ecommerce-personal/waf.tf): one regional ACL, AWS Common and Known Bad Inputs managed groups, and one per-IP rate rule. Paid Bot Control, CAPTCHA, Marketplace rules, extra body inspection and capacity above the included WCU allowance are excluded.
- [Monitoring](../retail-ecommerce-personal/monitoring.tf): three operational alarms plus two target-tracking alarms. Five standard metrics are budgeted at gross list price; free allowances may reduce the bill. No custom metrics, detailed monitoring, dashboards or log ingestion are budgeted.
- [Releases](../retail-ecommerce-personal/storefront-release.tf): an existing S3 bucket held the project release before teardown. The S3 line is a small project allocation, **not the cost of the entire shared bucket**. Other objects and retained versions require separate accounting.
- [HTTPS](../retail-ecommerce-personal/https.tf): ACM is modeled as a non-exportable public certificate used with the ALB, with no additional certificate charge. Exportable certificates and Private CA are excluded.
- Domain registration/renewal at Dynadot is separate. Use the current registrar invoice and currency; no CAD/USD conversion is assumed. No Route 53 hosted zone is included.

## Scaling scenarios

| Scenario | Estimated monthly USD | Meaning |
| --- | ---: | --- |
| Two-server baseline | $129.50 | All assumptions above |
| Three servers for the full month | $137.74 | Adds $7.592 compute + $0.64 assumed disk; traffic unchanged |
| Baseline with internet allowance available | $128.60 | Removes the $0.90 gross egress provision only |

An extra private `t3.micro` adds $0.0104 per running hour plus prorated disk storage before credits and traffic. A full-month third server adds $8.232. This is not a ceiling: usage can increase even at the Auto Scaling maximum.

T3 Unlimited surplus CPU credits for Linux are $0.05 per vCPU-hour under the referenced pricing. Load tests can therefore cost more than instance hours alone. AWS's 100 GB monthly internet egress allowance is shared across eligible services and regions; this model does not assume it remains available. See [EC2 pricing](https://aws.amazon.com/ec2/pricing/on-demand/).

## AWS Pricing Calculator report status

The calculator was used in Ohio to check EC2, ALB, IPv4 and WAF inputs. **No downloaded report or durable share link was saved.** The browser session ended before export. This report and JSON are independently authored calculations, not an AWS-exported report.

The VPC form required regional NAT gateway fields even when estimating zonal NAT; blank/zero regional counts failed validation. Do not add fictitious regional resources to make it save. Document zonal NAT separately until that calculator issue is resolved.

The [calculator recreation guide](CALCULATOR.md) records inputs and reconciliation steps. The export remains outstanding; any future artifact must disclose exclusions and reconcile its total.

## Optimization recommendations

1. **Prioritize NAT:** gateway hours alone are $65.70/month, about 51% of this model. Retain both for the two-AZ design. One gateway could save $32.85/month plus $3.65 for its IPv4 address, but loses per-AZ egress resilience and can add cross-AZ charges. No such change was made.
2. Consider an S3 gateway endpoint for releases. It can avoid NAT processing for eligible S3 traffic, but does not eliminate NAT hourly cost or other outbound needs. At 10 GB/month, processing savings are at most $0.45. Compare paid endpoint hourly charges before adding them. See [AWS NAT cost guidance](https://docs.aws.amazon.com/vpc/latest/userguide/nat-gateway-pricing.html).
3. Keep automatic scale-in enabled and monitor CPU credits. Preserve the two-server minimum where availability is required.
4. Remove confirmed unused resources only through a reviewed teardown plan. Stopping EC2 alone leaves ALB, NAT, disk and public IP costs, and Auto Scaling may replace stopped instances. This update performed no teardown.
5. Configure actual/forecast AWS Budget alerts for the intended run duration. A $150 monthly warning would provide modest headroom, but is not a spending cap and **was not configured by this work**.
6. Apply retention policies to obsolete S3 releases after agreeing recovery requirements; retain a known-good artifact.
7. Consider Savings Plans only for stable long-lived compute. Avoid a commitment solely for this temporary demonstration; compute is a small share of total cost.

## Sources and actual-cost reconciliation

Rates reviewed December 5, 2026; select Ohio where a region selector is available. Prices can change.

- [AWS Pricing Calculator](https://calculator.aws/), [EC2 On-Demand](https://aws.amazon.com/ec2/pricing/on-demand/), [EBS](https://aws.amazon.com/ebs/pricing/).
- [VPC pricing](https://aws.amazon.com/vpc/pricing/) — NAT and public IPv4.
- [Elastic Load Balancing](https://aws.amazon.com/elasticloadbalancing/pricing/) — ALB hours and LCUs.
- [WAF](https://aws.amazon.com/waf/pricing/) — ACL, rule references and requests.
- [CloudWatch](https://aws.amazon.com/cloudwatch/pricing/) — alarm metrics.
- [S3 pricing](https://aws.amazon.com/s3/pricing/) and [AWS S3 cost example](https://docs.aws.amazon.com/solutions/latest/automated-security-response-on-aws/cost.html) — storage and requests.
- [SNS pricing](https://aws.amazon.com/sns/pricing/) and [SNS FAQ](https://aws.amazon.com/sns/faqs/) — publishing and email.
- [ACM](https://aws.amazon.com/certificate-manager/pricing/) — non-exportable certificates for integrated services.

Compare actual charges for the same calendar interval in Cost Explorer by service and usage type. Review NAT hours/bytes, IPv4 hours, EC2 hours/credits, EBS, ALB hours/LCUs, WAF and monitoring. Attribute shared resources carefully. Add taxes, registrar charges, snapshots/retained versions, cross-AZ/region traffic, API usage and resources outside this repository where applicable. Review billing exports before publishing them.

The [operational tests](../documentation/07-operational-guide.md#15-controlled-operational-tests--december-2-2026) are separate from cost estimation. Completion does not establish zero ongoing cost. This update supplies the planning model and recommendations; **the calculator export remains unavailable. A preliminary billing review was completed during teardown, but delayed final billing and account-wide reconciliation were not verified**.
