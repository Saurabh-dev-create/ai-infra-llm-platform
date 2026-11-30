#!/usr/bin/env bash
set -euo pipefail

export AWS_PROFILE=ai-infra-lab
export AWS_PAGER=""

REGION=ap-south-1
CLUSTER=ai-infra-lab
NAMESPACE=inference
NODEPOOL=gpu-inference
TIMEOUT=900

EXPECTED_CONTEXT="arn:aws:eks:${REGION}:882640845424:cluster/${CLUSTER}"

if [[ "$(kubectl config current-context)" != "$EXPECTED_CONTEXT" ]]; then
    echo "ERROR: Unexpected Kubernetes context"
    exit 1
fi

echo "WARNING: This will stop lab inference workloads."
echo "Stop incoming traffic and drain active requests first."

read -r -p "Type STOP-GPU to confirm: " CONFIRM

if [[ "$CONFIRM" != "STOP-GPU" ]]; then
    echo "Shutdown cancelled"
    exit 1
fi

echo "=== Disabling autoscaling ==="

kubectl -n "$NAMESPACE" delete scaledobject \
    vllm-queue-autoscaler \
    kserve-queue-autoscaler \
    --ignore-not-found=true \
    --timeout=120s

kubectl -n "$NAMESPACE" delete hpa \
    vllm-queue-hpa \
    kserve-external-queue-hpa \
    --ignore-not-found=true \
    --timeout=120s

echo "=== Stopping KServe inference ==="

kubectl -n "$NAMESPACE" delete inferenceservice \
    qwen3-8b \
    --ignore-not-found=true \
    --timeout=300s

echo "=== Stopping standalone inference ==="

if [[ -n "$(kubectl -n "$NAMESPACE" get deployment \
    vllm-qwen3 --ignore-not-found -o name)" ]]; then

    kubectl -n "$NAMESPACE" scale deployment \
        vllm-qwen3 --replicas=0
fi

kubectl delete pod gpu-validation \
    --ignore-not-found=true \
    --timeout=120s

echo "=== Removing GPU NodePool ==="

kubectl delete nodepool "$NODEPOOL" \
    --ignore-not-found=true \
    --wait=false

echo "=== Checking managed GPU node group ==="

DESIRED=$(aws eks describe-nodegroup \
    --cluster-name "$CLUSTER" \
    --nodegroup-name "${CLUSTER}-gpu" \
    --region "$REGION" \
    --query 'nodegroup.scalingConfig.desiredSize' \
    --output text)

if [[ "$DESIRED" != "0" ]]; then
    echo "WARNING: Managed GPU node group is not zero."
    echo "Use scripts/gpu-scale-down.sh separately."
    exit 1
fi

echo "=== Waiting for GPU termination ==="

DEADLINE=$((SECONDS + TIMEOUT))

while (( SECONDS < DEADLINE )); do

    CLAIMS=$(kubectl get nodeclaims \
        -l "karpenter.sh/nodepool=${NODEPOOL}" \
        -o json | jq '.items | length')

    NODES=$(kubectl get nodes \
        -l nodepool=gpu \
        -o json | jq '.items | length')

    INSTANCES=$(aws ec2 describe-instances \
        --region "$REGION" \
        --filters \
          "Name=instance-type,Values=g5.*,g6.*" \
          "Name=instance-state-name,Values=pending,running,stopping,stopped,shutting-down" \
        --output json |
        jq '[.Reservations[].Instances[]] | length')

    echo "NodeClaims=$CLAIMS Nodes=$NODES RegionalGPUInstances=$INSTANCES"

    if [[ "$CLAIMS" == "0" && "$NODES" == "0" && "$INSTANCES" == "0" ]]; then
        echo "PASS: Zero G5 and G6 instances remaining in region"
        echo "PASS: GPU shutdown completed"
        exit 0
    fi

    sleep 15
done

echo "ERROR: GPU shutdown verification timed out."
echo "Inspect remaining resources manually."
echo "Do not assume GPU charges have stopped."
exit 1
