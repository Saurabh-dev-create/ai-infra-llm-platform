# INC-004: GPU Resource Scheduling Failure

## Validation status

Live controlled incident validated on December 1, 2026.

## Fault injection

Created an isolated diagnostic pod requesting two GPUs.
The existing inference workload was not modified.

## Observed failure

- Total Kubernetes nodes: 3
- GPU nodes: 1
- GPU capacity per node: 1
- Existing GPU allocation: 1
- Diagnostic pod GPU request: 2
- Kubernetes event: FailedScheduling
- Two CPU nodes excluded by node selector
- GPU node reported insufficient nvidia.com/gpu
- Preemption was not helpful

## Karpenter investigation

Karpenter reported that no compatible instance type
had sufficient resources.

The GPU NodePool permits g5.xlarge instances.
Each instance provides one GPU.

A single pod requesting two GPUs cannot combine
GPU resources across separate Kubernetes nodes.

No additional NodeClaims were observed.

## Recovery

Deleted the isolated diagnostic pod at 21:10:22 UTC.

The existing inference service remained Ready at
the final validation checkpoint.

- Predictor: 1/1 Running
- Container restarts: 0
- KEDA Ready: True
- KEDA Paused: False

## Preventive actions

- Validate GPU requests against allowed instance types.
- Use admission policies for incompatible GPU requests.
- Monitor unschedulable GPU workloads.
- Align tensor parallelism with GPU topology.
- Validate NodePool capacity before model deployment.

## Limitations

- Isolated diagnostic pod, not a live model rollout.
- Successful scheduling on a two-GPU node was not tested.
- Continuous customer-facing availability was not measured.
- Dedicated scheduling alert delivery was not verified.

## Evidence

incidents/evidence/inc-004/incident.log
incidents/evidence/inc-004/fault-pod.yaml
