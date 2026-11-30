# INC-001 — GPU Memory Failure

## Incident metadata
- Environment: Controlled AI infrastructure lab
- Status: Prepared
- Live tested: No
- Severity: To be determined
- Incident start: Pending
- Detection time: Pending
- Recovery time: Pending

## Business impact
- Failed inference requests: Not measured
- Service downtime: Not measured
- Affected replicas: Not measured

## Timeline
| UTC timestamp | Event | Evidence |
|---|---|---|
| Pending | Healthy baseline | Pending |
| Pending | Fault injected | Pending |
| Pending | Alert triggered | Pending |
| Pending | Troubleshooting started | Pending |
| Pending | Root cause confirmed | Pending |
| Pending | Rollback initiated | Pending |
| Pending | Service recovered | Pending |

## Root cause hypothesis
Changing model precision from BF16 to FP32 increases
theoretical model weight memory beyond A10G capacity.

Actual failure mechanism must be confirmed from logs.

## Diagnostic evidence
- Kubernetes pod status
- Container logs
- Kubernetes events
- DCGM GPU memory metrics
- Prometheus alert state
- PagerDuty incident timeline

## Mitigation
Restore the known-good BF16 deployment configuration.

## Recovery validation
- Deployment available
- Authenticated inference smoke test successful
- GPU memory stable
- Alert resolved
- No unexpected container restarts

## Preventive actions
- Model memory capacity validation before deployment
- Approved runtime configuration validation
- GPU-aware model rollout strategy
- Application-specific availability alerting

## Lessons learned
Pending actual experiment.

## Evidence
Pending live execution.
