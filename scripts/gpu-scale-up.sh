#!/usr/bin/env bash

set -euo pipefail

PROFILE="ai-infra-lab"
REGION="ap-south-1"
CLUSTER="ai-infra-lab"
NODEGROUP="ai-infra-lab-gpu"

echo "WARNING: This operation launches a chargeable GPU instance."
echo "Instance types: g6.xlarge, g5.xlarge"
echo "Target GPU capacity: 1"

read -r -p "Type START-GPU to continue: " CONFIRM

if [[ "$CONFIRM" != "START-GPU" ]]; then
    echo "Operation cancelled."
    exit 0
fi

aws eks update-nodegroup-config \
    --cluster-name "$CLUSTER" \
    --nodegroup-name "$NODEGROUP" \
    --scaling-config minSize=0,maxSize=2,desiredSize=1 \
    --region "$REGION" \
    --profile "$PROFILE"

aws eks wait nodegroup-active \
    --cluster-name "$CLUSTER" \
    --nodegroup-name "$NODEGROUP" \
    --region "$REGION" \
    --profile "$PROFILE"

echo "Node group update completed."
echo "Verify Kubernetes node readiness and GPU registration."
