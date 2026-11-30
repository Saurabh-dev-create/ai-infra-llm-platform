#!/usr/bin/env bash
set -euo pipefail

export AWS_PROFILE=ai-infra-lab
export AWS_PAGER=""

REGION=ap-south-1
CLUSTER=ai-infra-lab

EXPECTED_CONTEXT="arn:aws:eks:${REGION}:882640845424:cluster/${CLUSTER}"

CURRENT_CONTEXT=$(kubectl config current-context)

if [[ "$CURRENT_CONTEXT" != "$EXPECTED_CONTEXT" ]]; then
    echo "ERROR: Unexpected Kubernetes context"
    exit 1
fi

echo "=== GPU Kubernetes nodes ==="
kubectl get nodes -l nodepool=gpu -o wide

echo "=== Karpenter GPU NodeClaims ==="
kubectl get nodeclaims \
    -l karpenter.sh/nodepool=gpu-inference

echo "=== Managed GPU node group ==="
aws eks describe-nodegroup \
    --cluster-name "$CLUSTER" \
    --nodegroup-name "${CLUSTER}-gpu" \
    --region "$REGION" \
    --query 'nodegroup.{Status:status,Scaling:scalingConfig}' \
    --output json

echo "=== Karpenter GPU EC2 instances ==="
aws ec2 describe-instances \
    --region "$REGION" \
    --filters \
        "Name=tag:Project,Values=AI-Infra-Lab" \
        "Name=tag:karpenter.sh/nodepool,Values=gpu-inference" \
        "Name=instance-state-name,Values=pending,running,stopping,stopped,shutting-down" \
    --query 'Reservations[].Instances[].{
        ID:InstanceId,
        Type:InstanceType,
        State:State.Name,
        AZ:Placement.AvailabilityZone
    }' \
    --output table

echo "=== All active G5 and G6 instances in region ==="
aws ec2 describe-instances \
    --region "$REGION" \
    --filters \
        "Name=instance-type,Values=g5.*,g6.*" \
        "Name=instance-state-name,Values=pending,running,stopping,stopped,shutting-down" \
    --query 'Reservations[].Instances[].{
        ID:InstanceId,
        State:State.Name,
        Tags:Tags
    }' \
    --output json
