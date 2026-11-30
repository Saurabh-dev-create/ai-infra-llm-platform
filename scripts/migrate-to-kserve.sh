#!/usr/bin/env bash

set -euo pipefail

cd "$(dirname "$0")/.."

echo "Current Kubernetes context:"
kubectl config current-context

echo "Checking prerequisites..."

kubectl -n kserve rollout status \
  deployment/kserve-controller-manager \
  --timeout=120s

kubectl -n inference get pvc llm-model-cache
kubectl -n inference get secret vllm-api-secret
kubectl -n inference get configmap model-config
kubectl -n inference get deployment vllm-qwen3

kubectl apply --dry-run=server \
  -f kubernetes/kserve/servingruntime.yaml

echo "WARNING: Migration causes temporary inference downtime."

read -r -p "Type MIGRATE to continue: " confirmation

if [[ "$confirmation" != "MIGRATE" ]]; then
    echo "Migration cancelled."
    exit 1
fi

echo "Scaling down standalone vLLM..."

kubectl -n inference scale \
  deployment/vllm-qwen3 --replicas=0

if [[ -n "$(kubectl -n inference get pods \
  -l app=vllm-qwen3 -o name)" ]]; then

    kubectl -n inference wait \
      --for=delete pod \
      -l app=vllm-qwen3 \
      --timeout=300s
fi

echo "Deploying KServe runtime..."

kubectl apply -f kubernetes/kserve/servingruntime.yaml

kubectl apply --dry-run=server \
  -f kubernetes/kserve/inferenceservice.yaml

kubectl apply -f kubernetes/kserve/inferenceservice.yaml

echo "Waiting for inference service readiness..."

kubectl -n inference wait \
  --for=condition=Ready \
  inferenceservice/qwen3-8b \
  --timeout=1800s

kubectl -n inference get inferenceservice qwen3-8b

echo "KServe migration completed."
