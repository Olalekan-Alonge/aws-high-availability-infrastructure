# Atelier Nord - Retail E-Commerce — Operational and Troubleshooting Guide

> **Historical project record:** the demonstration was decommissioned December 5, 2026. The storefront is offline and the AWS account remains open. See the [teardown record](08-teardown-2026-12-05.md). Runbooks apply only to a future authorized deployment; proposed extensions are not implemented features.

## 1. Purpose

This document describes operational procedures and troubleshooting practices for the AWS retail e-commerce infrastructure.

## 2. Routine Operational Activities

### Daily Checks
- Review EC2 instance health.
- Check Application Load Balancer target health.
- Review Auto Scaling activities.
- Inspect CloudWatch alarms.
- Confirm application accessibility.

### Weekly Checks
- Review security group configurations.
- Check infrastructure utilization.
- Review AWS service health.
- Inspect backup status where configured.
- Review unusual account activity.

### Monthly Checks
- Review AWS expenditure.
- Review IAM permissions.
- Check operating system patch status.
- Review infrastructure capacity.
- Evaluate security configurations.

## 3. Troubleshooting Procedures

### Application Unavailable
1. Check the Application Load Balancer status.
2. Inspect target group health.
3. Verify EC2 instance status.
4. Review application logs.
5. Check Security Group rules.
6. Verify DNS configuration where applicable.

### EC2 Instance Unhealthy
1. Inspect EC2 status checks.
2. Review system and application logs.
3. Check CPU and memory utilization.
4. Verify network connectivity.
5. Confirm application services are running.

### Auto Scaling Failure
1. Review Auto Scaling activity history.
2. Inspect launch template configuration.
3. Verify subnet IP availability.
4. Check IAM instance profile permissions.
5. Review EC2 service quotas.
6. Inspect launch failures.

### Network Connectivity Failure
1. Verify subnet associations.
2. Inspect route tables.
3. Check Internet Gateway attachment.
4. Verify NAT Gateway status where configured.
5. Review Security Groups and Network ACLs.

### High CPU Utilization
1. Inspect Amazon CloudWatch CPU metrics.
2. Identify resource-intensive processes.
3. Review application traffic.
4. Check Auto Scaling policies.
5. Evaluate instance capacity.

## 4. Incident Management

For each incident, record:

- Incident identification.
- Date and time.
- Affected AWS resources.
- Business impact.
- Investigation findings.
- Corrective action.
- Recovery confirmation.
- Preventive recommendations.

## 5. Backup and Recovery

Where backup services are deployed:

- Review backup policies.
- Monitor backup job status.
- Verify retention settings.
- Perform periodic recovery tests.
- Document recovery results.

## 6. Operational Security

- Review privileged IAM access.
- Monitor AWS CloudTrail activity.
- Apply security updates.
- Review Security Group rules.
- Protect application credentials.
- Investigate unusual access patterns.

## 7. Cost Monitoring

Review:
- EC2 instance utilization.
- NAT Gateway charges.
- Load Balancer costs.
- EBS storage utilization.
- Data transfer charges.
- CloudWatch costs.

## 8. Operational Status

This guide defines recommended operational procedures. Actual monitoring, backup, patching, and recovery capabilities must be verified against deployed services.

## 9. Verified storefront startup test — December 1, 2026

Evidence below was observed in the user's terminal during the guided deployment. It is a point-in-time record, not continuous monitoring.

- Active Terraform directory: `retail-ecommerce-personal/`.
- Region: `us-east-2`; Auto Scaling Group: `retail-ecommerce-asg`.
- Site: https://shop.lexyalonge.dev (demonstration checkout; no real payments or order processing).
- Launch template: `lt-09e09c94f70a4744e`; group selects `$Latest`.
- Approved release: `s3://lambdaweb-23f2db1fe5-us-east-2/retail-storefront/releases/25caeb8b2dae93527d440bf7a2cc40900a9c7b2081371036cb7a4620dfeff5ac/index.html`.
- SHA-256: `25caeb8b2dae93527d440bf7a2cc40900a9c7b2081371036cb7a4620dfeff5ac`.
- Bucket public-access blocking: all four settings true; encryption: AES256. The EC2 role has `s3:GetObject` permission for this release object only.

Temporary scale-out increased desired capacity from 2 to 3. Instance `i-06bb5fcadc78bc63a`, launched with template version 4, passed ALB health checks. SSM command `23ddb05f-bf50-4dac-ac2c-9fe67bc8cd79` returned Success, exit code 0, Apache `active`, and matching SHA-256 values for both `/var/www/html/index.html` and the response from `http://127.0.0.1/`. Its output included `PASS: Apache serves the approved storefront`.

The test instance was explicitly terminated with desired-capacity decrement. Subsequent group inspection showed desired capacity 2 and only the original instances `i-05b983ce3ffd0bffc` and `i-0871eb8b64588a64e`, both Healthy/InService. At that checkpoint, these original instances used launch-template version 2 and have the storefront deployed through SSM; future instances use the latest template. No rolling replacement of the original servers was performed.

The post-startup-test `terraform plan -input=false -no-color`, after renewing an expired login, returned: **No changes. Your infrastructure matches the configuration.** This check preceded the monitoring additions in section 13; it is not a post-monitoring drift check.

This proves one successful new-instance bootstrap and serving test. It does not prove cross-AZ failure recovery, load-based scaling policies, disaster recovery, or all future launches.

## 10. Resolved incidents and diagnosis

### New instances fail load balancer checks

During the first test, template version 3 ran `dnf install -y httpd awscli2`. EC2 console output showed `No match for argument: awscli2` and `Unable to find a match: awscli2`. The fail-fast script stopped before the storefront download and Apache startup. Auto Scaling replaced unhealthy test instances.

SSM inspection of an original server confirmed `/usr/bin/aws`, AWS CLI 2.38.0, and RPM `awscli-2-2.38.0-1.amzn2023.0.1.noarch`. The package name was corrected to `awscli-2`. Terraform validation and the reviewed plan passed; applying updated only the launch template. The version-4 test above then passed.

Repeated replacement attempts also encountered the account's reported 8-vCPU quota. This was a secondary launch constraint, not the initial startup failure. Cleanup restored capacity to 2 before retrying. Do not automatically request a quota increase or manually register targets to conceal bootstrap failures.

### Website deployment backup directory missing

The initial SSM deployment verified the transferred file but stopped at `mktemp` because `/var/backups` did not exist. It stopped before replacing the live index. Adding `mkdir -p /var/backups` before creating the unique backup directory resolved the error.

Historical previous-page backups were recorded at `/var/backups/retail-storefront.yWRb2u/index.html` on `i-05b983ce3ffd0bffc` and `/var/backups/retail-storefront.2ZR7zl/index.html` on `i-0871eb8b64588a64e`. Verify their existence and contents before any rollback. A later duplicate deployment may have backed up the new page, so the newest backup is not necessarily the desired rollback version. These on-instance backups disappear with instance storage; they are not independent disaster-recovery backups.

### Expired AWS session

The CLI/Terraform reported an expired OAuth refresh token or no valid credential sources. Run `aws login`, complete browser authentication yourself, and wait for profile-update confirmation before retrying the read operation. This refreshes local authentication; it does not change AWS resources. Do not save sign-in URLs, tokens, or credentials in documentation.

A failed `aws s3 cp ... - | shasum -a 256` produced the empty-input checksum beginning `e3b0c442`. That was not a checksum of the object. Download with explicit error checking before calculating or accepting a checksum.

## 11. Repeatable read-only checks

Use the active project directory and the correct AWS account. Resource identifiers below reflect the verified deployment; refresh them if infrastructure is replaced.

### Auto Scaling status

Purpose: inspect desired capacity and current membership. Expected low-load baseline: desired 2, two Healthy/InService instances. After enabling target tracking, desired capacity may legitimately rise to 3. Effect: read-only AWS request.

```sh
aws autoscaling describe-auto-scaling-groups \
  --region us-east-2 \
  --auto-scaling-group-names retail-ecommerce-asg \
  --query 'AutoScalingGroups[].{Desired:DesiredCapacity,Instances:Instances[].{ID:InstanceId,State:LifecycleState,Health:HealthStatus}}' \
  --output json --no-cli-pager
```

### Load balancer health

Purpose: verify actual target health rather than relying only on group status. Expected: serving targets healthy. Effect: read-only AWS request.

```sh
aws elbv2 describe-target-health \
  --region us-east-2 \
  --target-group-arn arn:aws:elasticloadbalancing:us-east-2:496178997956:targetgroup/retail-ecommerce-tg/185d5b14e73de596 \
  --query 'TargetHealthDescriptions[].{Instance:Target.Id,Status:TargetHealth.State,Reason:TargetHealth.Reason}' \
  --output json --no-cli-pager
```

### Replacement or launch failure

Purpose: inspect causes before changing capacity, security rules, or health checks. Expected: recent launch/termination records; failures may include ELB health-check or quota messages. Effect: read-only AWS request.

```sh
aws autoscaling describe-scaling-activities \
  --region us-east-2 \
  --auto-scaling-group-name retail-ecommerce-asg \
  --max-items 10 \
  --query 'Activities[].{Time:StartTime,Action:Description,Cause:Cause,Status:StatusCode,Message:StatusMessage}' \
  --output json --no-cli-pager
```

Retrieve the affected instance's console output or use SSM to inspect `/var/log/cloud-init-output.log`. Confirm the instance ID is current: a Target.NotRegistered result may refer to an instance already replaced. Inspect Apache status and validate both the file and HTTP-response checksum. Never accept a successful command submission as proof of command execution.

### Terraform drift

Purpose: compare deployed resources with configuration after tests. Expected: no changes at the verified baseline. Effect: reads AWS and may temporarily lock state; does not apply resource changes. Run from `retail-ecommerce-personal/`.

```sh
terraform plan -input=false -no-color
```

Do not apply Terraform during temporary scale-out without reviewing its proposed capacity changes. Saved plans and state may contain sensitive data and must stay out of Git.

## 12. Ongoing operations and optional broader validation

The four agreed operational tests are complete. The items below describe scope boundaries and future operations, not blockers to completion of that test sequence.

- HTTPS/DNS/ACM/WAF diagnostic and recovery guidance is documented in section 14. Section 15 records a controlled missing-User-Agent blocking test and storefront-file restoration. Certificate renewal, other WAF rules/rate limiting, and full disaster recovery remain untested.
- Section 15 verifies CPU-triggered scale-out and actual ALB-error detection with email delivery and automatic alarm recovery. Automatic scale-in remains untested because cleanup was manual. Log collection, patching, and backup retention remain unverified; the routine checklist does not establish these capabilities exist. EC2 memory metrics require additional collection.
- Document release updates for both running servers and future launches. Changing user data alone does not update existing instances. Keep the S3 release, expected checksum, and object-specific IAM permission aligned.
- Do not roll the launch template back to failed version 3. Version 2 installs the old placeholder; it is not a complete storefront recovery solution.
- Storefront-file restoration from the approved S3 release was verified on one server (section 15). Previous-version rollback, database recovery, and infrastructure reconstruction were not tested. No payment backend or customer-order database has been implemented.

## 13. Monitoring, scaling, and email verification — December 1, 2026

Dates in this section use America/Toronto. AWS alarm datapoints displayed as December 2 UTC were observed during the December 1 evening session. Findings are point-in-time evidence, not a guarantee of present health.

### Deployed configuration

Terraform source: `retail-ecommerce-personal/monitoring.tf`. Initial apply completed with 4 added, 0 changed, 0 destroyed: one target-tracking policy and three operational alarms. The email follow-up completed with 2 added, 3 changed, 0 destroyed: an SNS topic, an email subscription, and notification actions on the three alarms.

| Component | Configuration | Observed result |
|---|---|---|
| CPU policy | `retail-ecommerce-cpu-target`; ASGAverageCPUUtilization target 60%; warmup 300 seconds; scale-in enabled | Enabled; AWS-managed high and low alarms returned |
| Capacity bounds | Minimum 2, maximum 3 | Desired 2; both original instances Healthy/InService |
| Healthy targets | `retail-ecommerce-healthy_targets`; HealthyHostCount Minimum below 2 in 2 of 3 one-minute periods; missing data treated as breaching | OK; recent datapoints were 2 |
| ALB errors | `retail-ecommerce-alb_errors`; HTTPCode_ELB_5XX_Count Sum at least 5 in 2 of 3 one-minute periods; missing data not breaching | OK after initial INSUFFICIENT_DATA |
| Application errors | `retail-ecommerce-application_errors`; HTTPCode_Target_5XX_Count Sum at least 5 in 2 of 3 one-minute periods; missing data not breaching | OK after initial INSUFFICIENT_DATA |
| Notifications | SNS topic `arn:aws:sns:us-east-2:496178997956:retail-ecommerce-operations` | All three operational alarms have actions enabled and this topic in both AlarmActions and OKActions |
| Email | Recipient configured through local `terraform.tfvars` | PendingConfirmation was false; user supplied a screenshot confirming test-email arrival |

The CPU high alarm was OK at approximately 0.41% average CPU. The low alarm was ALARM with datapoints around 0.40–0.41%, below its AWS-managed threshold of 54%. This is a scale-in signal, not evidence of an outage. The minimum capacity of 2 still applies. Do not manually edit AWS-managed target-tracking alarms; configure the scaling policy instead.

Observed CPU data had five-minute timestamps. Detailed one-minute EC2 monitoring was not enabled by these changes. Faster response would require an explicitly reviewed monitoring update for existing instances as well as future launches. A five-minute warmup is not a promise that scaling occurs within five minutes. Burstable-instance CPU credits and the previously encountered regional vCPU quota can constrain scaling.

`compute.tf` now ignores drift in `desired_capacity` so Terraform does not reset decisions made by the scaling policy. Terraform still manages minimum and maximum capacity. Consequently, a no-changes plan alone no longer verifies the actual desired capacity: inspect the group separately.

### Email delivery evidence and limits

The authorized direct SNS test used subject `TEST - Retail storefront monitoring` and stated explicitly that no outage had been detected. SNS returned message ID `e8ef0fb6-50b9-5e7d-8ff5-6c3fc66d049a`. The user's screenshot at 10:47 PM Toronto time showed the message in the inbox, received at 10:46 PM.

This direct publish verifies the SNS-to-email delivery leg. It did not change alarm states or create application load. Do not save confirmation or unsubscribe URLs in the repository.

#### Alarm and recovery notification test — December 1, 2026

After approval, `retail-ecommerce-alb_errors` was manually set to ALARM with the reason: `TEST ONLY: Approved notification-path test. This state was set manually; it does not indicate detected ALB errors.` Preflight inspection confirmed actions were enabled and both ALARM and OK actions pointed to the operations SNS topic, with no scaling action attached to this alarm.

The user's inbox screenshots confirmed both notifications:

| Transition | Toronto time (December 1, 2026) | UTC time (December 2, 2026) | Evidence |
| --- | --- | --- | --- |
| OK → ALARM | 11:01:51 PM | 04:01:51 | Alarm email contained the explicit TEST ONLY reason |
| ALARM → OK | 11:02:45 PM | 04:02:45 | Recovery email reported no datapoints for three periods, treated as non-breaching |

**Result: CloudWatch → SNS → email delivery passed for both alarm and recovery transitions.** Normal metric evaluation returned the alarm to OK. The recovery reason reflects the configured missing-data behavior; it does not independently establish website health. This test did not generate real ALB errors, verify error-threshold detection, change thresholds, or exercise CPU scaling. No email confirmation or unsubscribe URLs are retained here.

The December 1 scale-out was manually initiated and verified automatic webpage installation. The subsequent December 2 test in section 15 demonstrated CPU-policy-triggered scale-out. Automatic scale-in remains untested.

### Operational alarm inspection

Purpose: inspect alarm state and notification wiring. Expected: three operational alarms, generally OK during normal conditions, with SNS actions enabled. Missing error metrics are treated as non-breaching, so an OK error alarm does not independently prove the site is reachable. Effect: read-only AWS request.

```sh
aws cloudwatch describe-alarms \
  --region us-east-2 \
  --alarm-name-prefix retail-ecommerce- \
  --query 'MetricAlarms[].{Name:AlarmName,State:StateValue,Reason:StateReason,ActionsEnabled:ActionsEnabled,AlarmActions:AlarmActions,RecoveryActions:OKActions}' \
  --output json --no-cli-pager
```

### Target-tracking inspection

Purpose: verify target-tracking settings and discover its current alarm names. Expected: enabled policy, target 60, warmup 300, scale-in enabled, and associated alarms. Effect: read-only AWS request.

```sh
aws autoscaling describe-policies \
  --region us-east-2 \
  --auto-scaling-group-name retail-ecommerce-asg \
  --policy-names retail-ecommerce-cpu-target \
  --query 'ScalingPolicies[].{Name:PolicyName,Enabled:Enabled,Warmup:EstimatedInstanceWarmup,Configuration:TargetTrackingConfiguration,Alarms:Alarms}' \
  --output json --no-cli-pager
```

Purpose: inspect CPU alarm data availability and evaluation. Expected: states with recent CPU datapoints; low ALARM can be normal at low load. Effect: read-only AWS request.

```sh
aws cloudwatch describe-alarms \
  --region us-east-2 \
  --alarm-name-prefix TargetTracking-retail-ecommerce-asg- \
  --query 'MetricAlarms[].{Name:AlarmName,State:StateValue,Reason:StateReason,ActionsEnabled:ActionsEnabled}' \
  --output json --no-cli-pager
```

### Response procedures

- Healthy-target alarm: inspect current target health, group membership, scaling activities, and cloud-init/Apache logs. Check metric absence as well as unhealthy servers. Avoid launching repeated replacements without diagnosing bootstrap errors.
- ALB 5xx alarm: inspect target connectivity, healthy capacity, and load-balancer metrics. Distinguish load-balancer-generated failures from application-generated responses.
- Application 5xx alarm: inspect Apache/application logs via SSM, recent deployments, and the response from localhost. Do not assume WAF caused a 5xx response.
- Missing email: check the subscription is confirmed, the alarm actually changed state, actions are enabled, and SNS appears in the correct action lists. Inspect alarm action history and topic permissions if needed. Check the inbox/spam folder. A direct publish only tests the SNS delivery leg.
- Persistent CPU INSUFFICIENT_DATA: inspect EC2 metric availability, timestamps, monitoring interval, and the group dimension before changing thresholds.
- Unexpected desired capacity: inspect policy and scaling activities; distinguish normal target tracking from manual tests. Do not run a cleanup command that decrements desired capacity without identifying a specific authorized test instance and checking the current group.

### Remaining validation

The post-monitoring and email-subscription `terraform plan -input=false -no-color` completed successfully and returned **No changes. Your infrastructure matches the configuration.** Its refresh included the three operational alarms, CPU scaling policy, SNS topic, and email subscription. No apply was required. Inspect actual capacity separately because Terraform ignores desired-capacity changes made by the scaling policy.

The approved manual alarm-transition and automatic recovery notification test passed as recorded above. Section 15 adds December 2 evidence for actual ALB-error detection, CPU-triggered scale-out, WAF blocking, and storefront-file restoration. The broader gaps in section 12 remain outstanding. The no-changes plan above predates these December 2 exercises; it is not a fresh post-test drift check.

## 14. HTTPS, DNS, ACM, and WAF troubleshooting

### Deployment status and scope

These components were deployed before teardown. Prior checks established that the custom hostname resolved to the ALB, the ACM certificate was issued, HTTPS served the site, HTTP redirected to HTTPS, and the regional WAF ACL was associated with the ALB. The commands below are a runbook for future diagnosis; they were not rerun while writing this section.

TLS terminates at the ALB. The ALB forwards HTTP to the private web servers on port 80. DNS is maintained outside Terraform at the authoritative provider (Dynadot in the deployment session). Terraform manages the certificate, listeners, WAF, and association; its DNS outputs are instructions, not DNS-provider resources.

| Symptom | Investigate first |
|---|---|
| Hostname cannot resolve | Authoritative nameservers and storefront CNAME |
| Certificate warning | Exact hostname, certificate expiry/status, HTTPS listener certificate |
| HTTP does not redirect | Port-80 listener and redirect action |
| HTTPS timeout | DNS, ALB status/listeners, security groups and connectivity |
| HTTP 502/503/504 | ALB target health, Apache, target connectivity, application logs |
| HTTP 403 | WAF metrics/association and application response; 403 alone does not establish WAF as the source |
| Certificate renewal warning | ACM renewal details, public validation CNAME, certificate association |

### DNS checks

Purpose: identify authoritative nameservers. Expected: the current DNS provider's nameserver records; investigate any unexpected provider change. Effect: DNS lookup only.

```sh
dig +short NS lexyalonge.dev
```

Purpose: inspect the storefront CNAME. Expected at this deployment: `retail-ecommerce-alb-1138211313.us-east-2.elb.amazonaws.com.` Effect: DNS lookup only.

```sh
dig +noall +answer shop.lexyalonge.dev CNAME
```

If the answer is missing or unexpected, inspect the record at the authoritative DNS provider. A resolver can cache old records until their TTL expires. Compare an authoritative response with the recursive resolver response before assuming the record was not saved. Use the actual nameserver returned by the first command when making an authoritative query.

The storefront CNAME and ACM validation CNAME are different records. Keep both. Do not enter `https://`, a path, or a port in a CNAME destination. Check for duplicated domain suffixes in registrar interfaces and spelling mistakes; a missing first `r` in `retail-ecommerce-alb...` was corrected during this project. Confirm the current ALB DNS name if the ALB has since been replaced.

Purpose: check the certificate-validation CNAME retained from this deployment. Expected destination: `_9a592ee1699bac0046f0d2debcdba553.wzccmgtwzk.acm-validations.aws.` Effect: DNS lookup only.

```sh
dig +noall +answer _8b291f9d505b44e10cb062cc2a4469c6.shop.lexyalonge.dev CNAME
```

Use the current ACM certificate's validation record if its identity has changed. Preserve the leading underscore. Do not delete the validation record after issuance: DNS-validated managed renewal relies on the required public validation records and continued use of the certificate by an AWS service. See [AWS DNS renewal requirements](https://docs.aws.amazon.com/acm/latest/userguide/dns-renewal-validation.html).

### HTTPS and listener checks

Purpose: request the storefront with normal TLS hostname and trust validation. Expected: HTTP 200 for the deployed static page and no certificate error. Effect: a read-only website GET, which may be logged and counted in metrics; no configuration changes.

```sh
curl --connect-timeout 10 --max-time 20 --silent --show-error \
  --output /dev/null --write-out 'HTTPS status: %{http_code}\n' \
  https://shop.lexyalonge.dev/
```

Purpose: inspect the HTTP redirect without following it. Expected: HTTP 301 and a Location pointing to HTTPS on the same hostname. Effect: a read-only HTTP request.

```sh
curl --connect-timeout 10 --max-time 20 --silent --show-error \
  --dump-header - --output /dev/null http://shop.lexyalonge.dev/
```

Do not use `curl -k` to declare TLS healthy. Browsers enforce HTTPS for `.dev`, so plain HTTP is not a usable browser recovery strategy. Testing the raw ALB hostname over HTTPS can produce a hostname mismatch because the certificate covers the storefront hostname.

Purpose: inspect listener protocols, certificate references, and routing actions. Expected: port 80 redirects to HTTPS; port 443 uses HTTPS and forwards to the storefront target group. Effect: read-only AWS request.

```sh
aws elbv2 describe-listeners \
  --region us-east-2 \
  --load-balancer-arn arn:aws:elasticloadbalancing:us-east-2:496178997956:loadbalancer/app/retail-ecommerce-alb/8f57aceffa05f613 \
  --query 'Listeners[].{Port:Port,Protocol:Protocol,TLS: SslPolicy,Certificates:Certificates,Actions:DefaultActions}' \
  --output json --no-cli-pager
```

If HTTPS responds with backend errors, use the target-health procedure in section 11. Inspect Apache and the page checksum through SSM. Do not expose private-instance port 80 directly to the internet to bypass the ALB.

### ACM issuance and renewal

Purpose: inspect certificate status, expiry, association, validation, and renewal details. Expected historical baseline: ISSUED, coverage of `shop.lexyalonge.dev`, and an ALB association. RenewalSummary may be absent outside a renewal workflow; absence alone is not a failure. Effect: read-only AWS request.

```sh
aws acm describe-certificate \
  --region us-east-2 \
  --certificate-arn arn:aws:acm:us-east-2:496178997956:certificate/c23b57a6-31ab-494e-b49b-dd401ee9302c \
  --query 'Certificate.{Status:Status,Domain:DomainName,Names:SubjectAlternativeNames,Expires:NotAfter,InUseBy:InUseBy,Validation:DomainValidationOptions,RenewalEligibility:RenewalEligibility,Renewal:RenewalSummary,FailureReason:FailureReason}' \
  --output json --no-cli-pager
```

For pending validation, compare the exact ACM record against public DNS and check authoritative nameservers. For renewal failure, retain the validation record, inspect renewal status/reasons and certificate association, and investigate relevant DNS/CAA errors before requesting another certificate. An ALB certificate must be in the ALB's region, here us-east-2. Do not delete a working certificate as the first response. Reference: [AWS renewal troubleshooting](https://docs.aws.amazon.com/acm/latest/userguide/troubleshooting-renewal.html).

### WAF association and blocked requests

Purpose: verify the actual web ACL attached to the ALB. Expected: `retail-ecommerce-web-acl`, default Allow, CommonRuleSet priority 10, KnownBadInputsRuleSet priority 20, and PerIPRateLimit priority 30. Effect: read-only AWS request.

```sh
aws wafv2 get-web-acl-for-resource \
  --region us-east-2 \
  --resource-arn arn:aws:elasticloadbalancing:us-east-2:496178997956:loadbalancer/app/retail-ecommerce-alb/8f57aceffa05f613 \
  --query 'WebACL.{Name:Name,ARN:ARN,DefaultAction:DefaultAction,Rules:Rules,Visibility:VisibilityConfig}' \
  --output json --no-cli-pager
```

The configured rate rule aggregates by source IP over 300 seconds, with a default limit of 2,000. It is an approximate rate control, not an exact request counter. Clients behind a shared public IP share that rate. Confirm the live rule before interpreting a rate-related block.

For a suspected false positive, record the time, path, method, response status, and relevant non-sensitive request details. Correlate with WAF AllowedRequests/BlockedRequests metrics and inspect application logs. Metrics alone cannot identify the exact offending request. Never copy session cookies, authorization headers, or personal request bodies into the guide.

The project enables WAF metrics but disables request sampling and does not configure full request logging. Therefore, the runbook cannot assume detailed WAF request evidence exists. To investigate further, prepare a separately reviewed logging/sampling change with appropriate redaction, retention, and cost considerations. AWS recommends request samples or WAF logs to identify blocking rules: [AWS WAF 403 troubleshooting](https://www.repost.aws/knowledge-center/waf-block-respond-403-forbidden-error).

The three operational alarms added in section 13 monitor healthy targets and 5xx errors; they do not constitute a WAF-block/403 alarm. Do not detach the entire ACL or disable all managed rules merely because one request returns 403. If evidence identifies a false positive, make a narrow Terraform rule adjustment, review its plan and security impact, and verify legitimate traffic afterward. Section 15 records a controlled missing-header blocking test. Rate-limit and other managed-rule tests remain unperformed.

### Recovery and change control

1. Record the failing symptom and inspect the relevant layer above before changing anything.
2. DNS typo: restore the verified intended record at the authoritative provider, retain ACM validation, then check authoritative and recursive answers and HTTPS. Do not reuse an obsolete ALB name after resource replacement.
3. Certificate/listener problem: restore a known valid in-region certificate/listener configuration through a reviewed Terraform plan; preserve working HTTPS until its replacement is validated. Do not disable HTTPS as a rollback for this `.dev` site.
4. WAF false positive: restore a known-good narrow rule configuration through Terraform after checking the evidence. Do not use a stale whole-project saved plan as a rule rollback.
5. Website-content regression: select and verify a known-good release, update the checksum/S3 permission/startup configuration together, and deploy it to existing servers as a separate operation. A launch-template edit alone does not update their pages. Review current scaling behavior before any rollout or instance removal.
6. Verify hostname resolution, trusted HTTPS, expected page content, target health, alarm state, and relevant WAF behavior. Record actual results and remaining uncertainty.

These procedures alone are not test evidence; section 15 records the specific exercises completed. Existing state/plan files can contain sensitive information; preserve them securely and do not commit them or credentials to Git.

## 15. Controlled operational tests — December 2, 2026

Times below use America/Toronto. Evidence was read from the user's terminal and supplied email screenshots. These are point-in-time results.

### CPU-triggered scale-out — passed; manual cleanup verified

Baseline: minimum 2, desired 2, maximum 3. Original instances `i-05b983ce3ffd0bffc` and `i-0871eb8b64588a64e` were Healthy/InService. Both were t3.micro with basic monitoring and unlimited CPU credits. Their scale-in protection was temporarily enabled from an initial false setting.

SSM command `a80d2e8b-15c7-4a2c-b3a4-c722ff3c2287` ran two low-priority CPU workers per original server, each bounded by a 1,200-second timeout. Both executions eventually returned Success. Group CPU measurements reached approximately 99.998% and 99.882%.

At 08:09:06, the high-CPU alarm triggered `retail-ecommerce-cpu-target`, increasing desired capacity from 2 to 3. Scaling activity explicitly attributed the change to the alarm/policy. New instance `i-04db0f86aaadaf8c4` subsequently became Healthy/InService. This demonstrates policy-triggered scale-out, unlike the earlier manual startup test.

After the workers finished and the high alarm returned to OK (46.35% reported CPU), the temporary instance was explicitly terminated with desired-capacity decrement at 08:26:29. The EC2 termination waiter completed without error. Both originals' protection was restored to false. Final group inspection showed only the original Healthy/InService instances, minimum 2, desired 2, maximum 3. Automatic scale-in was not demonstrated. The successful bounded workload completed without a separate process-list inspection; no stress packages were installed.

### WAF missing-header blocking — corroborated

The ALB association showed the Common Rule Set and Known Bad Inputs group without action overrides, plus the IP rate-limit rule. Metrics were enabled and request sampling disabled. A normal HTTPS request returned 200. One controlled request to `/?waf_test=no_user_agent` with the User-Agent header omitted returned 403.

The `AWS/WAFV2` `BlockedRequests` metric with dimensions WebACL `retail-ecommerce-web-acl`, ManagedRuleGroup `AWSManagedRulesCommonRuleSet`, ManagedRuleGroupRule `NoUserAgent_HEADER`, and Region `us-east-2` reported one block at 08:42 and another at 10:08. This corroborates the intended rule's blocking behavior, but aggregate metrics cannot uniquely identify the test request or explain the later block. No full request log was used. No rules or resources were changed for this exercise. Other managed rules and rate limiting were not tested.

### Storefront-file restoration from S3 — passed

Inspection command `adb6e30e-a436-491f-85fd-b1cc86315d1d` on `i-05b983ce3ffd0bffc` found the historical backup `/var/backups/retail-storefront.yWRb2u/index.html` was 173 bytes and differed from the current 59,723-byte storefront. It was not used for this restoration.

The approved release was recovered from the existing S3 object recorded in section 9. Its expected SHA-256 was `25caeb8b2dae93527d440bf7a2cc40900a9c7b2081371036cb7a4620dfeff5ac`. Isolated recovery command `173b13a6-5d4d-45ed-8a9f-eb154fa547b3` downloaded the file to a temporary directory, verified the checksum, and compared it byte-for-byte with the live file. It returned Success, exit 0, and a PASS message.

Restoration command `99568f51-9521-4fb4-909d-0e3045533806` verified the existing page and downloaded release, preserved file permissions, ownership, and SELinux context, then atomically replaced the live index with the same approved content. It verified the checksum of Apache's localhost HTTP response and reported Apache active, Success, exit 0, and `PASS: S3 release restored to live directory and served correctly`. Cleanup traps removed temporary files; no separate directory listing was collected. Public HTTPS subsequently returned 200. The second server was unchanged.

Scope: recovery and restoration of one storefront HTML release on one server. No deliberate data loss, older-version rollback, database restore, external-asset recovery, infrastructure reconstruction, retention-policy validation, or complete disaster-recovery exercise was performed.

### Real ALB-error detection and notification — passed

The existing alarm monitored `HTTPCode_ELB_5XX_Count` for `app/retail-ecommerce-alb/8f57aceffa05f613`, threshold at least 5, Sum over 60 seconds, two of three periods, with SNS actions enabled.

A temporary empty target group `retail-alarm-test-20261202` (ARN suffix `fa1498aa1ee19ed7`) was created in VPC `vpc-0a285d8db2339e7bb`. A priority-100 HTTPS listener rule (ARN suffix `55f10fbbcff35aca`) forwarded only `/__alb_alarm_test_20261202` to it. The default storefront route was preserved. Baseline requests returned storefront 200 and test route 503. A bounded loop then issued 36 additional requests, all returning 503.

Observed ALB error counts at 13:04–13:08 were 1, 8, 12, 11, and 5, totaling 37 and consistent with the preliminary request plus the loop. At 13:09:45 the alarm entered ALARM based on qualifying counts of 12 and 8. The user's email screenshot confirmed delivery of the threshold-triggered notification. No manual alarm-state change was used in this exercise.

Cleanup deleted the temporary rule and target group. Verification showed only the default listener rule and `TargetGroupNotFound` for the temporary group. Public HTTPS returned 200. At 13:18:45 the alarm automatically returned to OK; its reason stated one datapoint was received for three periods and two missing datapoints were treated as non-breaching. A recovery email for this particular exercise was not supplied as evidence.

### Completion and scope boundaries

The four agreed exercises are complete, with supporting evidence and verified removal of temporary AWS test resources. Original servers and deployment resources were retained at the December 2 test checkpoint; they were subsequently removed on December 5. Capacity reduction was manual; recovery covered the storefront file on one server. Automatic scale-in, broader WAF coverage, and full infrastructure disaster recovery are optional additional validation outside this completed scope, not unfinished steps in the agreed sequence. Section 12 describes ongoing operational considerations.

After cleanup on December 2, `terraform -chdir=/Users/lexyalonge/Downloads/aws-high-availability-infrastructure/retail-ecommerce-personal plan -input=false -no-color` completed with **No changes. Your infrastructure matches the configuration.** No apply was needed. This verifies the configuration Terraform manages; it does not discover arbitrary unmanaged resources or independently verify ignored desired capacity. Separate checks above established the two-instance baseline and removal of the temporary listener rule and target group.
