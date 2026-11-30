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
