# Storefront HTTPS and WAF rollout

Status as of December 2, 2026: deployed and verified for DNS resolution, certificate issuance, HTTPS access, HTTP redirect, and WAF-to-ALB association. The agreed controlled WAF test passed: a normal request returned 200, a missing-User-Agent request returned 403, and rule metrics corroborated blocking. Aggregate metrics do not uniquely identify the request. Certificate renewal and other WAF/rate-limit exercises are outside the completed test scope. These are point-in-time observations. Use this directory, not the sibling `terraform` directory. See [the completed test record](../documentation/07-operational-guide.md#15-controlled-operational-tests--december-2-2026).

For ongoing diagnosis, see [the operational guide](../documentation/07-operational-guide.md#14-https-dns-acm-and-waf-troubleshooting). The deployment sequence below is retained for reference; do not repeat it on the live site or disable HTTPS as a routine troubleshooting step.

## Configuration

- Region default: `us-east-2`; availability zones: `us-east-2a` and `us-east-2b`.
- Hostname: `shop.lexyalonge.dev`.
- `enable_https` defaults to `false` to permit external DNS validation before enabling HTTPS.
- WAF is associated with the ALB on deployment, independently of the HTTPS switch. AWS Common and Known Bad Inputs managed rule groups use their normal actions. The rate rule blocks source IPs exceeding the configured approximate rate (default 2,000 requests per five minutes).
- CloudWatch WAF metrics are enabled. Request sampling and full request logging are not enabled. Review logging requirements separately.
- WAF incurs AWS charges. Test legitimate application requests for false positives; tune rules before production use. Shared NAT clients share the per-IP rate limit.
- TLS terminates at the ALB; target traffic remains HTTP on port 80.

## Deployment sequence — only after approval

1. Review a fresh Terraform plan from this directory. Do not reuse the existing saved plans: they predate these changes. Check for unrelated changes or replacements before approving deployment.
2. Deploy with `enable_https = false`. This requests the ACM certificate and adds WAF while preserving the existing HTTP listener. Certificate issuance remains pending until DNS validation is completed.
3. Use the `acm_dns_validation_records` output to publish the exact CNAME name and value at the domain's authoritative DNS provider. The registrar may be Dynadot, but verify the active nameservers first. Retain this record for automatic renewal. No DNS provider is managed by this configuration.
4. After DNS propagation, set `enable_https = true` in the local variable file and review a fresh plan. Deployment waits for ACM validation, creates the HTTPS listener, then changes HTTP to an HTTPS redirect. Certificate validation can time out if DNS is incorrect; fix DNS before retrying.
5. Publish the `storefront_dns_record` CNAME (`shop` under `lexyalonge.dev`) pointing to the ALB DNS name. Avoid entering the domain suffix twice if the DNS interface appends it automatically.
6. Verify the HTTPS certificate and hostname, HTTP redirect, target health, both ASG instances, and WAF metrics with legitimate and controlled test requests.

The `.dev` namespace requires HTTPS in browsers, so do not expect the custom hostname to serve plain HTTP during the validation stage. Do not disable HTTPS after launch without reviewing the resulting outage for `.dev` clients.

## Local verification

`terraform fmt -check` and `terraform validate` check formatting and provider schema consistency. They do not prove certificate ownership, DNS propagation, live infrastructure health, AWS permissions, or a safe deployment plan.
