#!/usr/bin/env bash

set -euo pipefail

PROFILE="ai-infra-lab"
REGION="ap-south-1"

echo "=== GPU Node Group Configuration ==="

aws eks describe-nodegroup \
    --cluster-name ai-infra-lab \
    --nodegroup-name ai-infra-lab-gpu \
    --region "$REGION" \
    --profile "$PROFILE" \
    --query 'nodegroup.{Status:status,Scaling:scalingConfig}' \
    --output json

echo "=== Lab GPU EC2 Instances ==="

aws ec2 describe-instances \
    --region "$REGION" \
    --profile "$PROFILE" \
    --filters \
      "Name=instance-type,Values=g5.*,g6.*" \
      "Name=vpc-id,Values=vpc-074f6c24d2a1f19a0" \
      "Name=instance-state-name,Values=pending,running,stopping,shutting-down,stopped" \
    --query 'Reservations[].Instances[].{ID:InstanceId,Type:InstanceType,State:State.Name,AZ:Placement.AvailabilityZone}' \
    --output table
