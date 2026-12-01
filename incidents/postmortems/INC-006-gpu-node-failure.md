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

## Final V1 live validation

Status: Live validated.

### Incident timeline (UTC, December 1, 2026)

- 21:31:22 - GPU instance termination initiated.
- 21:31:23 - Termination request accepted.
- 21:32:00 - ASG replacement launch activity started.
- 21:32:57 - Replacement Kubernetes node observed Ready.
- 21:34:26 - Replacement GPU allocatable capacity verified.
- 21:38:25 - ASG launch and termination activities successful.
- 21:44:20 - InferenceService readiness verified.
- 21:45:40 - Authenticated inference recovery verified.

### Results

- Managed node group automatically replaced the failed instance.
- Original instance: g5.xlarge, NVIDIA A10G.
- Replacement instance: g6.xlarge, NVIDIA L4.
- Model readiness observed after 12 minutes 58 seconds.
- End-to-end inference verified after 14 minutes 18 seconds.
- Model weight download took 137.68 seconds.
- Unauthorized inference returned HTTP 401.
- Five authenticated requests returned HTTP 200.
- Average response latency: 1.942 seconds.
- Replacement GPU memory usage: 19290/23034 MiB.
- Zero replacement container restarts.
- Karpenter restored and KEDA unpaused.
- HPA restored with one replica.

### Alert evidence

- PagerDuty #45: Inference deployment unavailable.
- PagerDuty #46: GPU node NotReady, observed resolved.
- PagerDuty #47: Inference replica shortfall.
- PagerDuty #48: GPU XID telemetry unavailable.

### Limitations

- Single-replica architecture experienced unavailability.
- Exact API downtime was not continuously measured.
- GPU performance equivalence was not benchmarked.
- Automatic PagerDuty resolution actor was not verified.
- Recovery used ephemeral model caching, not PVC reattachment.
- Initial fault injection was blocked by IAM permissions.

### Recommendations

- Maintain warm GPU capacity for critical workloads.
- Reduce container image pull and model initialization time.
- Validate GPU compatibility across allowed instance types.
- Use multiple ready replicas for availability-sensitive services.

Evidence: incidents/evidence/inc-006/
