# INC-006 — GPU Node Failure and Inference Recovery

## Incident metadata
- Environment: Controlled AI infrastructure lab
- Status: Prepared
- Live tested: No
- Severity: Pending
- Incident duration: Pending

## Business impact
- Inference downtime: Pending
- Failed requests: Pending
- Interrupted streaming requests: Pending
- Recovery duration: Pending

## Root cause
Controlled termination of a GPU EC2 instance.

Actual recovery behavior must be measured.

## Recovery timeline

| Event | Timestamp | Evidence |
|---|---|---|
| Instance termination initiated | Pending | AWS API |
| Node failure detected | Pending | Kubernetes |
| Inference unavailable | Pending | Client probe |
| Replacement instance launched | Pending | ASG |
| Replacement node Ready | Pending | Kubernetes |
| GPU allocatable | Pending | Node status |
| EBS model cache attached | Pending | CSI |
| Model initialized | Pending | vLLM logs |
| Inference recovered | Pending | Authenticated request |

## Diagnostic evidence
- EC2 instance state transitions
- ASG scaling activities
- EKS managed node group health
- Kubernetes node conditions
- Pod scheduling events
- NVIDIA device plugin logs
- EBS volume attachment status
- Prometheus metrics
- PagerDuty incident timeline

## Recovery blockers
- GPU capacity unavailable
- Replacement node in incompatible availability zone
- EBS attachment delay
- GPU driver initialization failure
- Slow model initialization
- Stale pod or volume attachment state

## Mitigation
Verify infrastructure replacement and workload
recovery before making additional changes.

Do not delete the model cache PVC.

## Recovery validation
- Replacement node Ready
- GPU resources allocatable
- Inference deployment available
- Authenticated inference successful
- Alert state recovered

## Preventive actions
- Multi-replica inference
- Independent model caches
- Availability-zone-aware capacity planning
- GPU node monitoring
- Infrastructure recovery testing

## Lessons learned
Pending actual experiment.

## Evidence
Pending live execution.
