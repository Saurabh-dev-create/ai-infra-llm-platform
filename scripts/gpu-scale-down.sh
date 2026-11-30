#!/usr/bin/env bash

set -euo pipefail

PROFILE="ai-infra-lab"
REGION="ap-south-1"
CLUSTER="ai-infra-lab"
NODEGROUP="ai-infra-lab-gpu"

echo "WARNING: Stop GPU workloads before scaling down."
echo "Scaling the managed GPU node group to zero."

read -r -p "Type STOP-GPU to continue: " CONFIRM

if [[ "$CONFIRM" != "STOP-GPU" ]]; then
    echo "Operation cancelled."
    exit 0
fi

UPDATE_ID=$(aws eks update-nodegroup-config \
    --cluster-name "$CLUSTER" \
    --nodegroup-name "$NODEGROUP" \
    --scaling-config minSize=0,maxSize=2,desiredSize=0 \
    --region "$REGION" \
    --profile "$PROFILE" \
    --query 'update.id' \
    --output text)

echo "Update ID: $UPDATE_ID"

aws eks wait nodegroup-active \
    --cluster-name "$CLUSTER" \
    --nodegroup-name "$NODEGROUP" \
    --region "$REGION" \
    --profile "$PROFILE"

aws eks describe-update \
    --name "$CLUSTER" \
    --nodegroup-name "$NODEGROUP" \
    --update-id "$UPDATE_ID" \
    --region "$REGION" \
    --profile "$PROFILE" \
    --query 'update.{Status:status,Errors:errors}' \
    --output json

echo "Verify that all GPU instances have terminated."
