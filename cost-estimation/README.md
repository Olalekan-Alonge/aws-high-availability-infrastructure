# AWS Infrastructure Cost Estimation

This directory contains estimated infrastructure
costs and cost optimization recommendations.

## Cost Components

- Amazon EC2 instances
- Amazon Elastic Block Store (EBS)
- Application Load Balancer (ALB)
- NAT Gateway
- Amazon CloudWatch
- Public IPv4 addresses
- Data transfer

## Cost Estimation Methodology

- AWS Pricing Calculator
- Region-specific pricing
- Estimated monthly resource utilization
- On-Demand instance pricing
- Storage and network usage

## Cost Optimization Strategies

- Right-size EC2 instances.
- Configure efficient Auto Scaling policies.
- Monitor resource utilization.
- Remove unused resources.
- Evaluate Savings Plans for sustained workloads.
- Configure AWS Budgets and billing alerts.

## Planned Deliverables

- Monthly infrastructure cost estimate
- AWS Pricing Calculator report
- Resource-level cost breakdown
- Cost optimization recommendations

## Implementation Status

The four agreed operational tests and temporary-resource cleanup are complete as of December 2, 2026; see [operational evidence](../documentation/07-operational-guide.md#15-controlled-operational-tests--december-2-2026). Production resources remain deployed in us-east-2 and continue to incur charges. No final billing audit or comprehensive monthly cost calculation was performed by the test sequence. Any future estimate must use the actual deployed configuration and current prices; test completion is not a claim of zero ongoing cost.
