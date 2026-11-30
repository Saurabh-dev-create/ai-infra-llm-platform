#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

MODE="${1:---dry-run}"

if [[ "$MODE" != "--dry-run" ]]; then
    echo "ERROR: Live execution not authorized"
    exit 1
fi

cat <<'PLAN'
=== GPU Node Failure Incident Plan ===

1. Verify environment

aws sts get-caller-identity --profile ai-infra-lab

kubectl config current-context

kubectl get nodes \
    -L nodepool,topology.kubernetes.io/zone

2. Establish healthy baseline

kubectl get pods -n inference -o wide

kubectl get pvc -n inference

kubectl get pv

./scripts/gpu-status.sh

Verify authenticated inference.
Verify managed GPU desired capacity is exactly one.
Verify KEDA and Karpenter are inactive for this workload.

3. Identify target instance

kubectl get node <gpu-node> \
    -o jsonpath='{.spec.providerID}'

aws ec2 describe-instances \
    --instance-ids <verified-gpu-instance-id> \
    --region ap-south-1 \
    --profile ai-infra-lab

Verify cluster, node group, ASG, project tags,
instance type and instance ownership.

Verify that the target is not a protected instance.

4. Planned failure injection

Require explicit termination approval.

Terminate only the verified GPU lab instance.
Preserve managed node group desired capacity.
Do not terminate CPU nodes.
Do not delete the PVC.

5. Planned troubleshooting

kubectl get nodes -o wide

kubectl get pods -n inference -o wide

kubectl get events -A --sort-by=.lastTimestamp

aws eks describe-nodegroup \
    --cluster-name ai-infra-lab \
    --nodegroup-name <gpu-node-group> \
    --region ap-south-1 \
    --profile ai-infra-lab

aws autoscaling describe-scaling-activities \
    --auto-scaling-group-name <gpu-asg> \
    --region ap-south-1 \
    --profile ai-infra-lab

6. Verify storage recovery

kubectl get pv

kubectl get volumeattachments

kubectl describe pod <replacement-pod> -n inference

7. Verify GPU recovery

kubectl describe node <replacement-node>

kubectl get daemonsets -A

Verify NVIDIA device plugin readiness.
Verify nvidia.com/gpu allocatable capacity.

8. Verify inference recovery

kubectl rollout status deployment/vllm-qwen3 \
    -n inference --timeout=1800s

Verify authenticated inference.
Verify monitoring and alert resolution.
Record actual recovery duration.

9. Cost control

Stop inference workloads.
Scale managed GPU capacity to zero.
Verify actual GPU instance termination.

PLAN

echo "PASS: GPU node failure incident dry run complete"
echo "PASS: No AWS or Kubernetes commands executed"
