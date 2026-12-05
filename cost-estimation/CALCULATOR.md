# Recreate the AWS Pricing Calculator estimate

Prepared December 5, 2026. This is an input guide, **not an exported AWS report**. The browser session ended before export; no share URL is available.

Open [AWS Pricing Calculator](https://calculator.aws/), create an estimate, and select **US East (Ohio)**. Use 730 hours/month, On-Demand pricing and no Savings Plans or Reserved Instances.

| Service | Inputs | Expected gross monthly USD |
| --- | --- | ---: |
| EC2 | Linux/shared, 2 `t3.micro`, 100% use; gp3 8 GB each, no snapshots or extra IOPS | 16.464 including disks |
| VPC public IPv4 | 4 in-use addresses, zero idle | 14.60 |
| Zonal NAT | 2 gateways, 5 GB processed per gateway/month | 66.15 |
| Elastic Load Balancing | 1 regional Application Load Balancer; 1 average LCU allowance | 22.265 |
| WAF | 1 ACL, 1 direct rule, 0 custom groups, 2 managed groups, 1 million requests | 8.60 |
| CloudWatch | 5 standard-resolution alarm metrics; other usage zero | 0.50 before allowances |
| S3 | Standard, 1 GB, 1,000 GET and 100 PUT/month | 0.02390 |
| SNS | Standard, 100 publish requests at most 64 KB each; 100 email deliveries | 0.00205 before allowances |
| Internet transfer | 10 GB egress at $0.09/GB gross | 0.90 before shared allowance |

For ALB, entering 1 GB/hour processed for EC2 targets and leaving other dimensions empty produces the 1-LCU pricing allowance. This is a **pricing proxy, not measured traffic**. Do not infer internet/NAT traffic from it; those allowances are independent.

## Calculator limitation and reconciliation

The VPC form required regional NAT gateway fields when zonal NAT was selected. Blank or zero regional quantities failed validation. If this persists, save IPv4 separately and supplement the exported subtotal with **$66.15/month** for the two zonal gateways. Do not enter a regional gateway absent from the project.

Free allowances and rounding can change the calculator's displayed total. If only NAT is omitted and all other gross inputs match, the unrounded subtotal is **$63.35495**, plus **$66.15** NAT, totaling **$129.50495**. Explicitly reconcile any other omissions or discounts.

## Export checklist

1. Review every service's region, quantity, purchase option and storage setting.
2. Use the calculator's download control and save the original artifact here with a dated filename. Do not relabel a locally authored file as an AWS export.
3. Review the artifact for unrelated or sensitive information.
4. Add the actual filename and real share URL, if created, to this guide; document omissions and reconcile its total.
5. Commit the reviewed artifact. Until then, the calculator export remains outstanding.

## Reproduce the independent model

From the repository root:

```sh
python3 cost-estimation/calculate.py
```

**Reason:** verify the checked-in JSON arithmetic without AWS access.

**Expected result:** itemized costs followed by `Monthly total: USD 129.50` and `Annual total: USD 1554.06`. It reads local files and prints output without changing files or AWS resources. Node.js is not needed.
