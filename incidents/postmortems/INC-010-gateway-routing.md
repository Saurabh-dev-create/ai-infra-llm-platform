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

## Final V1 live validation

Status: Missing backend routing failure live validated.

### Timeline (UTC, December 1, 2026)

- 21:53:05 - Missing backend reference injected.
- 21:53:06 - Gateway controller reported BackendNotFound.
- 21:53:21 - Troubleshooting began.
- 21:53:42 - Recovery and cleanup verified.

### Observed results

- Baseline diagnostic route returned HTTP 200.
- Route Accepted=True but ResolvedRefs=False.
- Gateway reported BackendNotFound.
- Broken diagnostic route returned HTTP 500.
- Canonical inference route returned HTTP 200.
- Predictor Service and EndpointSlice remained present.
- Predictor remained Running with zero restarts.
- Restoring the backend reference recovered HTTP 200.
- Diagnostic route was deleted successfully.
- Final InferenceService Ready=True.
- No additional NodeClaims observed.

### Root cause

The HTTPRoute referenced a nonexistent Kubernetes Service.
The application and GPU infrastructure remained healthy.

### Limitations

- Model-list API used for routing validation.
- Token generation was not continuously tested.
- Hostname failure was not separately injected.
- Dedicated gateway alert delivery was not verified.
- Exact diagnostic route downtime was not measured.

Evidence: incidents/evidence/inc-010/incident.log
