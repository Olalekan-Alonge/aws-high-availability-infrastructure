# AWS Infrastructure Testing and Validation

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

Test results will be documented using actual
infrastructure validation evidence.
