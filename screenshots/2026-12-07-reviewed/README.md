# Reviewed infrastructure evidence

Reviewed and added December 7, 2026. These are historical screenshots supplied by the project owner, **not a new deployment or live inspection**. The infrastructure was decommissioned December 5; the AWS account remains open. Upload date is not capture date. Where timestamps are absent, no exact capture time is asserted.

Eight of sixteen submissions were selected for additional technical detail. Existing gallery images remain unchanged. Selected originals contain visible AWS account/resource identifiers and console display names, but no visible passwords, access keys, session tokens, private keys, state contents or unsubscribe links. Images were copied unchanged; captions interpret their scope without modifying evidence.

## 1. Three-instance test capacity

![Three healthy instances during the scaling test](01-three-instance-test-capacity.png)

Shows three healthy `t3.micro` instances and scale-in protection on two rows. Adds a contemporaneous capacity view to the [existing scaling activity evidence](../2026-12-04/10-cpu-triggered-scale-out.jpg). It does not independently identify the trigger or prove automatic scale-in. The operational record documents automatic scale-out and manual capacity cleanup.

## 2. Private EC2 instance configuration

![Private instance configuration and two-AZ instance list](02-private-ec2-instance-details.png)

Shows two running instances across `us-east-2a` and `us-east-2b`, passing status checks. The selected instance has no public IPv4 address, an IAM role, IMDSv2 required and no key pair assigned at launch. This adds configuration detail beyond the existing Auto Scaling baseline. It does not by itself prove that a Systems Manager connection succeeded; detailed monitoring is shown disabled.

## 3. CPU, network and credit metrics

![EC2 CPU network and credit charts](03-ec2-cpu-network-credit-metrics.png)

Shows CPU utilization, network activity and CPU-credit metrics for the two instances during the selected interval. This is low-utilization operational evidence, not the CPU stress-test interval or proof of sustained load capacity.

## 4. Private subnet configuration

![Private subnet CIDR routing association and public IP assignment setting](04-private-subnet-details.png)

Shows the project public/private subnet CIDRs and details for private application subnet 1: `10.0.11.0/24`, AZ `us-east-2a`, a private route-table association and automatic public IPv4 assignment disabled. This adds settings absent from the [existing VPC map](../2026-12-04/04-vpc-resource-map.jpg). Route entries are not displayed here.

## 5. Default network ACL rules

![Default network ACL inbound and outbound rules](05-default-network-acl-rules.png)

Shows the private subnet using the VPC default NACL. Rule 100 allows all IPv4 traffic in both directions, followed by the wildcard deny rule. This is **not evidence of a custom restrictive NACL**. The displayed NACL does not establish internet reachability; routes, addresses and security groups also matter.

## 6. ALB security group summary

![Application Load Balancer security group summary](06-alb-security-group-summary.png)

Shows the distinct ALB security group, project VPC association and counts of two inbound entries and one outbound entry. Exact ports and source/destination restrictions are not displayed in this screenshot; consult the Terraform configuration for those rules.

## 7. Web security group summary

![Web server security group summary](07-web-security-group-summary.png)

Shows the separate web-server security group with one inbound and two outbound entries. This complements the ALB group view; neither summary alone proves least-privilege enforcement or the exact rules.

## 8. Low-CPU target-tracking alarm

![Low CPU target tracking alarm details](08-low-cpu-target-tracking-alarm.png)

Shows the policy-managed low-CPU alarm in ALARM: average CPU below 42% for 15 of 15 one-minute datapoints, with actions enabled. This is a scaling signal, not an application outage. It does **not prove that an instance was automatically terminated**. See the [operational test record](../../documentation/07-operational-guide.md#15-controlled-operational-tests--december-2-2026) for actual scaling and cleanup evidence.

## Selection decisions for all 16 submissions

Numbers refer to the order supplied by the owner.

| Submission | Decision | Reason |
| --- | --- | --- |
| 1: three-instance Auto Scaling view | Included | Adds test-capacity/protection detail to the existing activity log. |
| 2: threshold alarm email | Omitted | Same event already documented by `14b-threshold-alarm-email.jpg`; existing image is more focused. |
| 3: EC2 instance details | Included | Adds private addressing, IAM role, IMDSv2 and key-pair settings. |
| 4: EC2 metric charts | Included | Adds CPU, network and credit views. |
| 5: cropped subnet list | Omitted | Less complete than submission 6. |
| 6: private subnet details | Included | Adds concrete subnet settings and CIDRs. |
| 7: internet gateway | Omitted | Attachment/connectivity already represented in the existing VPC resource map. |
| 8: cropped NACL tab | Omitted | Submission 9 includes the actual rules. |
| 9: complete NACL rules | Included | Adds default allow-all NACL evidence with an explicit limitation. |
| 10: ALB security group | Included | Distinct ALB group summary. |
| 11: web security group | Included | Distinct backend group summary. |
| 12: public route-table associations | Omitted | Association information already represented in the VPC map; route entries are not shown. |
| 13: cropped alarm header | Omitted | Incomplete and already covered by existing alarm evidence. |
| 14: ALB alarm details | Omitted | Overlaps the existing alarm inventory and more informative error-history graph. |
| 15: low-CPU alarm | Included | Adds the metric graph and policy-managed alarm details. |
| 16: healthy target summary | Omitted | Existing `05b-healthy-targets.jpg` shows both registered targets, AZs and healthy status. |

These are semantic overlap decisions, not claims that every omitted file is byte-identical. No uploaded originals were deleted. The previously collected [gallery](../2026-12-04/) retains the stronger overlapping evidence.
