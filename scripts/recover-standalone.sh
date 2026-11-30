#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

CONTEXT="$(kubectl config current-context)"

if [[ "$CONTEXT" != "arn:aws:eks:ap-south-1:882640845424:cluster/ai-infra-lab" ]]; then
    echo "ERROR: Unexpected Kubernetes context"
    exit 1
fi

echo "WARNING: Restoring standalone vLLM causes downtime."

read -r -p "Type RECOVER to continue: " confirmation
[[ "$confirmation" == "RECOVER" ]] || exit 1

kubectl -n inference get deployment vllm-qwen3
kubectl -n inference get pvc llm-model-cache

kubectl -n inference delete inferenceservice qwen3-8b \
    --ignore-not-found=true \
    --wait=true \
    --timeout=300s

SELECTOR="serving.kserve.io/inferenceservice=qwen3-8b"

if [[ -n "$(kubectl -n inference get pods -l "$SELECTOR" -o name)" ]]; then
    kubectl -n inference wait --for=delete pod \
        -l "$SELECTOR" --timeout=300s
fi

kubectl apply -f releases/v1.0.0/model-config.yaml

kubectl -n inference scale deployment/vllm-qwen3 \
    --replicas=1

kubectl -n inference rollout status \
    deployment/vllm-qwen3 \
    --timeout=1800s

echo "Standalone deployment ready."
echo "Run inference smoke tests."
