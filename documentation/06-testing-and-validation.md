# AWS Retail E-Commerce — Testing and Validation

## 1. Testing Overview

This document defines the testing procedures for validating the availability, scalability, connectivity, and security of the AWS retail e-commerce infrastructure.

Testing results must be supported by actual AWS console evidence.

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

### Scale-In Test

1. Stop the test workload.
2. Allow the scaling cooldown or warm-up period to complete.
3. Observe Auto Scaling activities.
4. Verify that excess instances are terminated according to the configured policy.

Expected result: The Auto Scaling Group returns toward its desired capacity.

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
| NET-01 | VPC connectivity | Pending | Screenshot |
| ALB-01 | Target health | Pending | Screenshot |
| EC2-01 | Instance health | Pending | Screenshot |
| ASG-01 | Scale-out | Pending | Screenshot |
| ASG-02 | Scale-in | Pending | Screenshot |
| HA-01 | Multi-AZ availability | Pending | Screenshot |
| SEC-01 | Security Group validation | Pending | Screenshot |
| MON-01 | CloudWatch monitoring | Pending | Screenshot |

## 10. Testing Evidence

Store actual test evidence in the repository's screenshots directory.

Do not mark a test as successful until the corresponding result has been observed and recorded.

## 11. Implementation Status

This document defines the validation plan. Test outcomes remain pending until supported by actual deployment evidence.
