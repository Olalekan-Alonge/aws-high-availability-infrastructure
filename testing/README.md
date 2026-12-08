# AWS Infrastructure Testing and Validation

> **Historical evidence:** the project infrastructure was decommissioned December 5, 2026. The storefront is offline. See the [teardown record](../documentation/08-teardown-2026-12-05.md).

This directory contains test procedures, validation
results, and performance evidence for the AWS
high-availability infrastructure project.

## Testing Objectives

- Verify application availability.
- Validate load balancing across EC2 instances.
- Confirm automatic horizontal scaling.
- Validate infrastructure fault tolerance.
- Verify network security and isolation.
- Monitor infrastructure performance.

## Test Scenarios

### Application Availability
- Verify application access through the ALB endpoint.
- Confirm successful HTTP responses.

### Load Balancing
- Verify target group health.
- Confirm traffic distribution across instances.

### Auto Scaling
- Generate CPU load on an EC2 instance.
- Verify automatic scale-out.
- Verify scale-in after load reduction.

### High Availability
- Simulate EC2 instance failure.
- Verify automatic instance replacement.
- Confirm application availability during testing.

### Network Security
- Validate Security Group rules.
- Verify private subnet isolation.
- Confirm authorized network connectivity.

### Monitoring
- Review Amazon CloudWatch metrics.
- Validate CPU utilization and scaling activity.

## Planned Testing Deliverables

- Test plan
- Test execution results
- Performance metrics
- Validation screenshots
- Troubleshooting findings

## Implementation Status

The four agreed operational tests and cleanup are complete as of December 2, 2026: CPU-triggered scale-out, controlled WAF blocking, storefront-file restoration from S3, and real ALB-error detection with email and automatic alarm recovery. Capacity was manually returned to two healthy originals. Temporary AWS test resources were removed; the final Terraform plan reported no changes.

See the [results register](../documentation/06-testing-and-validation.md) and [evidence](../documentation/07-operational-guide.md#15-controlled-operational-tests--december-2-2026). The broader scenarios above, including automatic scale-in and failure simulation, are optional future validation rather than unfinished steps in the completed four-test sequence.
