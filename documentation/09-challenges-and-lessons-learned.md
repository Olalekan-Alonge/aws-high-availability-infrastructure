# Project Challenges and Lessons Learned

Prepared December 5, 2026 for the Atelier Nord - Retail E-Commerce AWS infrastructure project in `us-east-2`.

The demonstration used Terraform, a two-AZ VPC, private EC2 instances, an Application Load Balancer, Auto Scaling, NAT gateways, ACM, WAF, S3 release storage, Systems Manager, CloudWatch and SNS. It provided a demonstration storefront, not a production payment or order-processing backend. The infrastructure was subsequently decommissioned at the owner's request; the AWS account remains open.

This retrospective separates recorded implementation challenges from potential risks. A mitigation recommendation does not mean that the control was implemented or tested.

## 1. Challenges encountered during implementation

| Challenge | Response and lesson | Evidence or limitation |
| --- | --- | --- |
| Expired AWS login session prevented Terraform access | Renew the session and verify the account before operating on resources. Do not embed access keys in configuration to bypass authentication problems. | Encountered during planning and again before teardown. |
| Manual changes caused infrastructure drift | Inspect the refreshed plan and explain unexpected creates or updates before applying. | An earlier plan detected a deleted ALB and proposed restoring infrastructure beyond the intended WAF/ACM additions. |
| Replacement-instance startup failed | Inspect bootstrap logs, outbound connectivity, package installation and release access; correct the startup process before retrying. | [Operational troubleshooting](07-operational-guide.md). A running instance alone was not proof of a healthy storefront. |
| Replacement attempts encountered a vCPU quota constraint | Check account quotas before testing and remove temporary capacity before retrying. | The operational record distinguishes this secondary quota constraint from the original startup problem. |
| A deployment backup directory was missing | Ensure required directories exist and stop on command failures before replacing the live file. | The deployment initially stopped because `/var/backups` was absent. |
| DNS entry mistakes complicated certificate and storefront setup | Copy exact record names and destinations; check authoritative DNS and avoid duplicated suffixes or missing characters. | ACM validation and ALB hostname configuration required careful checking. |
| Scaling-test cleanup needed to preserve original instances | Use temporary protection narrowly, identify the test instance explicitly and restore protection/capacity afterward. | CPU-triggered scale-out passed; the temporary instance was manually removed. Automatic scale-in was not established by that cleanup. |
| Notification delivery needed stronger evidence than a test email | Test a real metric threshold separately from a manually forced alarm or direct SNS message. | Controlled ALB 503 responses triggered the configured alarm, email delivery and subsequent automatic recovery. |
| Historical on-instance backups were not sufficient recovery evidence | Inspect backup contents and verify an independent release by checksum before restoring. | Recovery restored the approved S3 HTML release on one server and verified the served response. |
| Teardown waited for instance termination | Inspect scaling activity and allow normal connection draining instead of assuming failure. | Both instances were unprotected and terminating; the Auto Scaling group finished after connection draining. |
| Other-region inventory requests were denied | Document audit boundaries and preserve unrelated resources; do not claim account-wide zero cost. | Ohio cleanup succeeded, but the broader regional audit was access-restricted. |
| Calculator export was not completed | Preserve a reproducible independent cost model and label the missing artifact explicitly. | [Cost report](../cost-estimation/README.md) and [calculator recreation guide](../cost-estimation/CALCULATOR.md). |

## 2. Potential challenges and how to overcome them

### Terraform and configuration management

| Potential challenge | How to overcome it |
| --- | --- |
| Lost, exposed or concurrently modified Terraform state | Use encrypted, access-controlled state storage with versioning and locking. Keep state, saved plans and private inputs out of public GitHub. |
| Deploying from the wrong directory | Identify `retail-ecommerce-personal/` as this demonstration's configuration; distinguish it from the separate `terraform/` directory. |
| Different Terraform/provider versions on another computer | Respect version constraints and the committed lock file. Reinitialize dependencies on the new machine and review upgrades. |
| Unavailable AMI or incompatible instance architecture | Verify the regional AMI and architecture before rebuilding; test replacement instances before rolling out a new launch-template version. |
| Stale resource IDs or pre-teardown state used for rebuilding | Use the current post-teardown state and a fresh reviewed plan. Treat old state as historical evidence, not proof that deleted resources still exist. |
| Unreviewed or unrelated changes in a deployment plan | Review all creates, updates, replacements and deletions. Separate routine deployment changes from unrelated infrastructure work. |

### Networking and availability

| Potential challenge | How to overcome it |
| --- | --- |
| Availability Zone failure | Distribute capacity across AZs and test failover. Placement alone does not prove application recovery or sufficient surviving capacity. |
| Private servers cannot reach package repositories or release storage | Verify subnet routing, NAT health, outbound security rules and IAM permissions. Evaluate an S3 gateway endpoint for release downloads. |
| NAT cost versus availability tradeoff | Compare per-AZ resilience with gateway, IPv4 and transfer costs. Do not consolidate gateways without acknowledging the failure-domain and cross-AZ tradeoffs. |
| Security groups block legitimate requests | Trace the path from client to ALB to target. Limit backend ingress to the ALB security group while allowing necessary outbound dependencies. |
| EC2 is running but ALB targets are unhealthy | Check the web server, listening port, health-check path, response status, startup logs and security groups. |
| DNS continues pointing at a deleted ALB | Update or remove obsolete storefront records after decommissioning; use the new ALB hostname after a rebuild. |

### Auto Scaling and release deployment

| Potential challenge | How to overcome it |
| --- | --- |
| New servers launch with an old page or placeholder | Bootstrap from a specific approved release and verify its checksum. Test a newly launched instance, not only existing servers. |
| Servers serve inconsistent versions | Use immutable release identifiers and verify every target. Avoid relying on manual edits to running instances. |
| Bootstrap scripts partially fail | Make scripts repeatable, check exit status, create required directories and retain useful failure logs. |
| Scaling reacts slowly or oscillates | Tune target utilization, warm-up and capacity limits against observed workload behaviour. |
| Instance protection prevents expected scale-in | Apply protection temporarily for a defined purpose, then remove it and verify the intended baseline. |
| A failed release has no reliable rollback | Keep an independently stored known-good artifact and test the rollback procedure, including the served response. |

### HTTPS, DNS and security

| Potential challenge | How to overcome it |
| --- | --- |
| ACM validation stays pending | Check exact validation CNAME names/values at the authoritative DNS provider and investigate propagation or entry errors. |
| HTTPS listener or certificate mismatch | Verify certificate status, hostname coverage, region, listener attachment and forwarding behaviour before routing customers to the site. |
| Certificate renewal fails | Preserve validation records and monitor certificate status while the site is deployed. |
| WAF blocks legitimate shoppers | Investigate the matching rule and request evidence; test narrowly scoped exceptions rather than disabling protection globally. |
| WAF is treated as complete application security | Combine it with patching, secure code, IAM restrictions, network isolation and appropriate logging. |
| Credentials or private Terraform data enter Git history | Review staged files, maintain ignore rules and use secret scanning. Rotate any exposed credentials rather than merely deleting the visible file. |
| Instance or operator permissions are excessive | Separate runtime and deployment access. Grant only required actions on the intended resources; use instance roles instead of static embedded keys. |

### Monitoring, recovery and testing

| Potential challenge | How to overcome it |
| --- | --- |
| A successful SNS test is mistaken for working failure detection | Test notification delivery and actual metric-triggered alarm behaviour separately. |
| Missing metrics are interpreted as healthy traffic | Choose missing-data handling deliberately and combine error alarms with healthy-target and availability checks. |
| Insufficient logs delay diagnosis | Define required application, bootstrap and access logs, centralize them where appropriate and set retention. Logging coverage was not comprehensively verified by this project. |
| Backups vanish when EC2 instances terminate | Store recovery artifacts independently of instance disks and verify their integrity. |
| File restoration is described as full disaster recovery | State the actual recovery scope. A full recovery exercise must also validate infrastructure, dependencies, DNS, HTTPS and the user journey. |
| Tests cause an outage or uncontrolled costs | Use bounded workloads, dedicated test paths, stop conditions, a recorded baseline and a cleanup checklist. |
| Documentation overstates completion | Separate reference designs, deployed configuration, observed outcomes and unverified capabilities; date each record. |

### Cost control and application scope

| Potential challenge | How to overcome it |
| --- | --- |
| Charges continue after closing a terminal or stopping EC2 | Account for NAT, ALB, disks and IPv4 allocations. Use a reviewed teardown when the demonstration is no longer required. |
| Credits conceal underlying billable usage | Review usage and credits separately. A near-zero net total is not proof that no resources are consuming services. |
| Resources exist outside Terraform or the primary region | Check service inventories beyond Terraform state, distinguish shared resources and document denied or incomplete checks. |
| Estimates differ from actual bills | Replace assumptions with measurements and include retained storage, traffic, CPU credits, taxes and other applicable charges. Allow for billing-data delay. |
| Demo checkout is mistaken for production commerce | Clearly label the demonstration. Real commerce requires secure payments, orders, inventory, customer-data handling and backend persistence. |
| External images or assets disappear | Preserve appropriately licensed assets in controlled storage and include them in deployment and recovery plans. |
| Recovery material is only on one computer | Keep a trusted encrypted off-device copy. Local file permissions do not provide encryption or protection against losing the device. |

## 3. Key lessons learned

1. Use Terraform to make infrastructure repeatable and traceable.
2. Review every plan before applying or destroying resources.
3. Keep Terraform state, credentials and sensitive variables out of GitHub.
4. Use IAM roles for EC2 access instead of embedded AWS access keys.
5. Place application servers in private subnets behind the ALB.
6. Distribute servers across Availability Zones and verify recovery behaviour.
7. Check application health, not merely instance power state.
8. Make startup scripts reliable enough for replacement servers.
9. Use versioned artifacts and checksums for consistent deployments.
10. Check quotas before scaling or load testing.
11. Distinguish automatic scale-out, automatic scale-in and manual cleanup.
12. Remove temporary scale-in protection after testing.
13. Enter ACM and storefront DNS records precisely.
14. Update DNS after an ALB is replaced or deleted.
15. Test WAF blocking and normal legitimate access.
16. Verify alarm delivery separately from metric-triggered detection.
17. Store backups independently of the servers they protect.
18. Distinguish a file restore from complete disaster recovery.
19. Document observed results and explicitly identify unverified capabilities.
20. Monitor NAT, ALB, public IPv4 and storage costs alongside EC2.
21. Separate usage charges from credits when reviewing billing.
22. Verify deletion against AWS inventories; empty Terraform state alone is insufficient.
23. Preserve recovery material before teardown.
24. Remove unwanted project resources without closing the AWS account.
25. Clearly distinguish a demonstration storefront from production commerce.

## 4. Supporting project records

- [Testing and validation](06-testing-and-validation.md).
- [Operational guide and controlled-test evidence](07-operational-guide.md#15-controlled-operational-tests--december-2-2026).
- [HTTPS and WAF implementation notes](../retail-ecommerce-personal/HTTPS-WAF.md).
- [Cost estimation and assumptions](../cost-estimation/README.md).

The recorded exercises demonstrated CPU-triggered scale-out, controlled WAF blocking, restoration of the approved storefront file and actual ALB-error alarm detection. Manual capacity cleanup does not prove automatic scale-in; restoration of one HTML release does not prove complete infrastructure disaster recovery. These distinctions preserve the value and accuracy of the evidence.
