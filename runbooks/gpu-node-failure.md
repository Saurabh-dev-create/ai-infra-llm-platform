# GPU Node Failure Incident

## Symptoms
- GPU node becomes NotReady or Unknown
- Inference endpoint becomes unavailable
- Inference pod becomes unreachable
- Replacement pod remains Pending
- GPU metrics disappear

## Kubernetes investigation

kubectl get nodes -L nodepool,topology.kubernetes.io/zone

kubectl describe node <failed-node>

kubectl get pods -n inference -o wide

kubectl get events -A --sort-by=.lastTimestamp

kubectl get leases -n kube-node-lease

## AWS investigation
- Identify the EC2 instance from node providerID
- Inspect EC2 instance state and status checks
- Inspect managed node group health
- Inspect Auto Scaling Group activity history
- Verify replacement instance capacity and AZ

## Storage investigation

kubectl get pvc -n inference

kubectl get pv

kubectl get volumeattachments

kubectl describe pod <replacement-pod> -n inference

## Possible root causes
- EC2 instance failure
- Kubelet failure
- Network connectivity failure
- GPU driver or hardware failure
- Replacement capacity unavailable
- EBS availability zone mismatch

## Mitigation
- Verify ASG replacement activity
- Verify replacement node readiness
- Verify NVIDIA device plugin initialization
- Verify GPU allocatable resources
- Verify EBS attachment and AZ compatibility
- Avoid deleting the model cache PVC
- Avoid force-deleting pods until node fencing is confirmed

## Recovery
- Replacement GPU node becomes Ready
- GPU resources become allocatable
- Inference pod becomes Ready
- Authenticated inference succeeds
- Alerts resolve
- Record actual recovery duration

## Prevention
- Multi-replica inference architecture
- Independent model caches per replica
- GPU capacity planning
- Node health monitoring
- Tested infrastructure recovery procedures
