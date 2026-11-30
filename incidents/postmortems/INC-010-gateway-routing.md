# INC-010 — KServe and Envoy Gateway Routing Failure

## Metadata
- Environment: Controlled AI infrastructure lab
- Status: Prepared
- Live tested: No

## Business impact
- Failed inference requests: Pending
- Gateway availability impact: Pending
- Failure duration: Pending
- Recovery duration: Pending

## Scenario A: Hostname mismatch

Root cause hypothesis:
Diagnostic HTTPRoute hostname does not match
the incoming request hostname.

Evidence:
- Direct inference response
- Gateway inference response
- HTTPRoute configuration
- Envoy access logs

Actual findings: Pending.

## Scenario B: Invalid backend reference

Root cause hypothesis:
HTTPRoute references a nonexistent Service.

Evidence:
- HTTPRoute ResolvedRefs condition
- Backend Service inventory
- EndpointSlice status
- Direct and gateway inference comparison

Actual findings: Pending.

## Recovery timeline

| Event | Timestamp |
|---|---|
| Fault injected | Pending |
| Failure detected | Pending |
| Troubleshooting started | Pending |
| Healthy route restored | Pending |
| Gateway inference recovered | Pending |
| Diagnostic route removed | Pending |

## Prevention
- Validate hostname and path configuration
- Validate backend references
- Monitor gateway-level HTTP failures
- Implement authenticated synthetic monitoring
- Test route changes before production deployment

## Lessons learned
Pending live execution.
