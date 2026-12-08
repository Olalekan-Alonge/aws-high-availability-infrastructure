# Atelier Nord - Retail E-Commerce — Testing and Validation

> **Historical project record:** the demonstration was decommissioned December 5, 2026. The storefront is offline and the AWS account remains open. See the [teardown record](08-teardown-2026-12-05.md). Runbooks apply only to a future authorized deployment; proposed extensions are not implemented features.

## 1. Testing Overview

This document defines the testing procedures for validating the availability, scalability, connectivity, and security of the AWS retail e-commerce infrastructure.

The four agreed operational tests are complete as of December 2, 2026. Results are supported by observed AWS CLI output, HTTP checks, checksums, and supplied console/email screenshots. Detailed evidence is recorded in [Operational Guide, section 15](07-operational-guide.md#15-controlled-operational-tests--december-2-2026).

## 2. Network Connectivity Testing

| Test | Validation | Expected Result |
|---|---|---|
| VPC configuration | Inspect VPC settings | Correct CIDR and DNS settings |
| Public subnet | Verify route table | Internet Gateway route present |
| Private subnet | Inspect route table | No direct Internet Gateway route |
| NAT Gateway | Test outbound connectivity | Private instances can access permitted external services |
| Network isolation | Inspect subnet associations | Public and private resources separated |

## 3. Application Load Balancer Testing

1. Open the EC2 console.
2. Navigate to Target Groups.
3. Inspect registered EC2 targets.
4. Verify target health.
5. Access the application using the load balancer DNS name.

Expected results:
- Targets register successfully.
- Health checks pass.
- Application requests reach healthy targets.

## 4. EC2 Instance Testing

Verify:
- EC2 instances launch successfully.
- Instances are deployed in the intended Availability Zones.
- Application services start correctly.
- Instances pass their health checks.
- Application connectivity works through the load balancer.

## 5. Auto Scaling Testing

### Scale-Out Test

1. Generate controlled application or CPU load.
2. Observe EC2 Auto Scaling activities.
3. Verify that additional instances launch when scaling conditions are met.
4. Confirm new instances register with the target group.

Expected result: The Auto Scaling Group increases capacity according to its configured policy.

### Automatic Scale-In — optional additional exercise

1. Stop the test workload.
2. Allow the scaling cooldown or warm-up period to complete.
3. Observe Auto Scaling activities.
4. Verify that excess instances are terminated according to the configured policy.

Expected result: The Auto Scaling Group returns toward its desired capacity.

Recorded cleanup for the completed CPU test used explicit termination with desired-capacity decrement. It restored two healthy original servers and their prior protection settings. Automatic policy-driven scale-in is not a completion requirement for the four agreed tests and was not demonstrated by that cleanup.

## 6. Availability Testing

Verify:
- Application access through the load balancer.
- Healthy targets across both Availability Zones.
- Load balancer health checks.
- Auto Scaling recovery when an instance becomes unhealthy.

Any Availability Zone failure simulation must be performed in a controlled environment.

## 7. Security Testing

Verify:
- EC2 instances do not have unintended public exposure.
- Security Groups restrict application access appropriately.
- Administrative access is controlled.
- IAM permissions follow least privilege.
- HTTPS is configured where required.
- Database access is restricted, if a database is deployed.

## 8. Monitoring and Performance Testing

Review available Amazon CloudWatch metrics:

- EC2 CPU utilization.
- Application Load Balancer request count.
- Target response time.
- Healthy and unhealthy host counts.
- Auto Scaling activities.

Record relevant observations and screenshots.

## 9. Test Results Register

| Test ID | Test Description | Result | Evidence |
|---|---|---|---|
| ALB-01 | Target health and public HTTPS | Passed | Both original targets healthy; public HTTP 200 |
| EC2-01 | Instance health and bootstrap | Passed | Healthy/InService servers; Apache and release checksum verified |
| ASG-01 | CPU-triggered automatic scale-out | Passed | High alarm triggered policy at 08:09:06, December 2; capacity 2 → 3 |
| ASG-02 | Test capacity cleanup | Completed manually | Temporary instance terminated; desired 2; original protection restored |
| WAF-01 | Controlled missing-User-Agent block | Passed within stated scope | Normal 200, test 403, NoUserAgent_HEADER blocked-request metrics |
| REC-01 | Storefront restoration from S3 | Passed | Approved release restored on one server; file and HTTP-response SHA-256 matched |
| MON-01 | Actual ALB 5xx detection and email | Passed | 37 intentional errors; threshold-driven ALARM at 13:09:45; email received |
| MON-02 | Automatic alarm recovery | Passed | OK at 13:18:45; public HTTPS 200 |
| CLEAN-01 | Temporary AWS test resources | Removed and verified | Test EC2 terminated, listener rule absent, temporary target group not found |
| IAC-01 | Post-test Terraform plan | Passed | No changes; no apply required |

Broader network/security audits, AZ-failure simulations, automatic scale-in, and complete infrastructure disaster recovery are outside the completed four-test scope. The original scenario lists above describe possible validation work, not additional outstanding acceptance criteria. No database tier or payment backend was tested or implemented.

## 10. Testing Evidence

Evidence summaries and command identifiers are retained in the operational guide. Curated screenshots are published in the [evidence gallery](../screenshots/README.md). They support the recorded results but are not a complete raw-output archive.

Do not mark a test as successful until the corresponding result has been observed and recorded.

## 11. Implementation Status

The agreed four-test validation sequence and cleanup are complete. Precise scope: automatic scale-out with manual return to baseline, one WAF blocking rule, restoration of the approved storefront file, and actual ALB-error detection with email and automatic alarm recovery. The final Terraform plan reported no changes. Ongoing operational tasks and optional broader tests do not reopen this completed sequence.
