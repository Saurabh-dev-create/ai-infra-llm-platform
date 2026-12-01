# INC-008 — KEDA and Karpenter Autoscaling Failure

## Metadata
- Environment: Controlled AI infrastructure lab
- Status: Prepared
- Live tested: No
- Severity: Pending

## Business impact
- Inference latency: Pending
- Failed requests: Pending
- Capacity shortfall duration: Pending

## Scenario A: KEDA

Root cause hypothesis: Invalid PromQL scaling query.

Evidence:
- Prometheus query error
- KEDA operator logs
- ScaledObject conditions
- HPA conditions
- Fallback replica behavior

Actual findings: Pending.

## Scenario B: Karpenter

Root cause hypothesis: Restrictive NodePool capacity limits.

Evidence:
- HPA desired replicas
- Pending pod events
- NodePool limits and resource status
- Karpenter controller logs
- NodeClaim status
- EC2 provisioning activity

Actual findings: Pending.

## Recovery timeline

| Event | Timestamp |
|---|---|
| Fault injection | Pending |
| First failure detected | Pending |
| Alert triggered | Pending |
| Troubleshooting started | Pending |
| Healthy configuration restored | Pending |
| Scaling recovered | Pending |
| Inference recovered | Pending |

## Prevention
- Validate scaling queries before deployment
- Monitor autoscaling conditions
- Configure safe fallback behavior
- Review GPU capacity constraints
- Maintain overload protection
- Test recovery regularly

## Lessons learned
Pending live execution.

## Final V1 live validation

Status: KEDA metric failure and fallback live validated.

### Incident timeline (UTC, December 1, 2026)

- 21:48:04 - Invalid Prometheus query injected.
- 21:48:20 - HPA metric observed as unknown.
- 21:48:36 - KEDA fallback observed active.
- 21:49:59 - Operator confirmed fallback metric generation.
- Original query restored successfully.

### Root cause

Malformed PromQL expression caused Prometheus HTTP 400.
KEDA recorded 10 metric failures.

### Recovery mechanism

- Fallback behavior: currentReplicasIfHigher.
- Configured fallback replicas: 1.
- HPA received normalized fallback metric of 4/4.
- Predictor replica count remained one.
- Restoring valid PromQL cleared fallback.
- HPA returned to 0/4.
- Predictor remained Running with zero restarts.
- InferenceService Ready=True after recovery.
- No additional NodeClaims observed.

### Limitations

- No continuous inference availability test during fault.
- Fallback under high traffic was not tested.
- Karpenter capacity failure was not separately injected.
- Fallback preserves capacity but cannot guarantee SLOs.

Evidence: incidents/evidence/inc-008/incident.log
