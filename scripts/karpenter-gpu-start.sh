#!/usr/bin/env bash
set -euo pipefail

export AWS_PROFILE=ai-infra-lab
export AWS_PAGER=""

REGION=ap-south-1
CLUSTER=ai-infra-lab

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)

EXPECTED_CONTEXT="arn:aws:eks:${REGION}:882640845424:cluster/${CLUSTER}"

if [[ "$(kubectl config current-context)" != "$EXPECTED_CONTEXT" ]]; then
    echo "ERROR: Unexpected Kubernetes context"
    exit 1
fi

echo "=== Checking managed GPU node group ==="

SCALING=$(aws eks describe-nodegroup \
    --cluster-name "$CLUSTER" \
    --nodegroup-name "${CLUSTER}-gpu" \
    --region "$REGION" \
    --query 'nodegroup.scalingConfig' \
    --output json)

if ! jq -e '.desiredSize == 0 and .minSize == 0' \
    <<< "$SCALING" > /dev/null; then

    echo "ERROR: Managed GPU node group must be disabled."
    exit 1
fi

echo "=== Checking Karpenter controller ==="

kubectl -n karpenter rollout status \
    deployment/karpenter --timeout=120s

echo "=== Retrieving EKS security group ==="

SG_ID=$(terraform \
    -chdir="$ROOT/terraform/environments/lab" \
    output -raw cluster_security_group_id)

if [[ ! "$SG_ID" =~ ^sg-[0-9a-f]+$ ]]; then
    echo "ERROR: Invalid security group ID"
    exit 1
fi

RENDERED=$(mktemp)
trap 'rm -f "$RENDERED"' EXIT

sed "s/REPLACE_WITH_EKS_SECURITY_GROUP_ID/${SG_ID}/g" \
    "$ROOT/kubernetes/autoscaling/karpenter/ec2nodeclass.yaml" \
    > "$RENDERED"

echo "=== Server-side validation ==="

kubectl apply --dry-run=server -f "$RENDERED"

echo "WARNING: GPU provisioning may generate AWS charges."
echo "Instance types: g6.xlarge, g5.xlarge"
echo "Planned maximum GPU nodes: 2"

read -r -p "Type START-GPU to confirm: " CONFIRM

if [[ "$CONFIRM" != "START-GPU" ]]; then
    echo "GPU activation cancelled"
    exit 1
fi

echo "=== Creating EC2NodeClass ==="

kubectl apply -f "$RENDERED"

kubectl wait \
    --for=condition=Ready \
    ec2nodeclass/gpu-nodeclass \
    --timeout=300s

echo "=== Validating and creating GPU NodePool ==="

kubectl apply --dry-run=server \
    -f "$ROOT/kubernetes/autoscaling/karpenter/nodepool.yaml"

kubectl apply \
    -f "$ROOT/kubernetes/autoscaling/karpenter/nodepool.yaml"

kubectl wait \
    --for=condition=Ready \
    nodepool/gpu-inference \
    --timeout=300s

echo "PASS: GPU provisioning enabled"

kubectl get nodepool gpu-inference
kubectl get ec2nodeclass gpu-nodeclass

echo "GPU instances may launch when GPU workloads are pending."
