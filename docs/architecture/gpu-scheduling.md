# GPU Scheduling Strategy

## CPU Node Pool
- Instance type: t3.large
- Desired capacity: 2
- Label: nodepool=cpu
- Purpose: Platform and monitoring workloads

## GPU Node Pool
- Instance type: g5.xlarge
- GPU: NVIDIA A10G
- Minimum capacity: 0
- Initial desired capacity: 0
- Maximum capacity: 2

## GPU Node Labels
- nodepool=gpu
- workload=inference

## GPU Node Taint
nvidia.com/gpu=true:NoSchedule

## GPU Workload Requirements
- Node selector: nodepool=gpu
- Toleration: nvidia.com/gpu=true:NoSchedule
- GPU resource: nvidia.com/gpu=1

## GPU Allocation Strategy
- One full GPU per inference replica
- No GPU time slicing
- No MPS sharing

## Cost Management
- GPU nodes remain at zero when not required.
- GPU provisioning requires explicit approval.
- Karpenter will later manage dynamic GPU capacity.
- Verify zero GPU capacity after testing.
