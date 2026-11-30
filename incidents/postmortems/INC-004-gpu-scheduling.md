# INC-004 — GPU Pod Scheduling Failure

## Incident metadata
- Environment: Controlled AI infrastructure lab
- Status: Prepared
- Live tested: No
- Severity: Pending
- Incident duration: Pending

## Business impact
- Inference availability: Pending
- Failed requests: Pending
- Recovery duration: Pending

## Root cause hypothesis
A deployment configuration regression requests
two GPUs per inference pod, while each available
g5.xlarge node provides only one GPU.

Actual scheduler events must confirm the cause.

## Configuration comparison

| Parameter | Baseline | Incident | Recovery |
|---|---|---|---|
| GPUs requested | 1 | 2 | 1 |
| GPUs per node | 1 | 1 | 1 |
| Pod phase | Pending measurement | Pending measurement | Pending measurement |
| Available replicas | Pending | Pending | Pending |
| Scheduler events | Pending | Pending | Pending |

## Diagnostic evidence
- Kubernetes pod conditions
- FailedScheduling events
- Node GPU capacity and allocatable resources
- Node resource allocations
- NVIDIA device plugin status
- Prometheus alert state
- PagerDuty incident timeline

## Mitigation
Restore the baseline deployment requesting
one GPU per inference pod.

Adding more single-GPU nodes cannot satisfy
a single pod requesting two GPUs.

## Preventive actions
- GPU resource validation in CI
- Workload and instance-type compatibility checks
- Admission policies for supported GPU configurations
- Unschedulable pod monitoring
- Deployment rollback procedures

## Recovery validation
- PodScheduled condition becomes True
- Inference pod becomes Ready
- Deployment becomes available
- Authenticated inference succeeds
- Alerts resolve

## Lessons learned
Pending actual experiment.

## Evidence
Pending live execution.
