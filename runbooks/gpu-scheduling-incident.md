# GPU Pod Scheduling Incident

## Symptoms
- Inference pod remains Pending
- PodScheduled condition is False
- FailedScheduling events
- Inference deployment unavailable

## Investigation

kubectl get pods -n inference -o wide

kubectl describe pod <pending-pod> -n inference

kubectl get nodes -L nodepool

kubectl describe node <gpu-node>

kubectl get events -n inference \
  --sort-by=.lastTimestamp

## Possible root causes
- GPU request exceeds node capacity
- GPU resources already allocated
- NVIDIA device plugin unavailable
- Missing GPU taint toleration
- Incorrect node selector or affinity
- GPU node provisioning failure
- Cloud GPU quota or capacity exhaustion

## Mitigation
For INC-004, restore the baseline deployment
requesting one GPU per pod.

Do not increase the number of single-GPU nodes
to satisfy a single pod requesting two GPUs.

## Recovery validation
- PodScheduled condition becomes True
- Pod reaches Running and Ready
- Deployment becomes available
- Authenticated inference succeeds
- Scheduling alert resolves

## Prevention
- Validate GPU resource requests in CI
- Match workload requirements to node capacity
- Monitor unschedulable inference pods
- Validate GPU configuration before rollout
