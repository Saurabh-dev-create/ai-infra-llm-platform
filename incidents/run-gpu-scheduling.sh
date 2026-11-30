#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

MODE="${1:---dry-run}"

if [[ "$MODE" != "--dry-run" ]]; then
    echo "ERROR: Live execution not yet authorized"
    exit 1
fi

BASELINE="kubernetes/inference/vllm-deployment.yaml"
FAULT="incidents/manifests/gpu-scheduling-deployment.yaml"

test -s "$BASELINE"
test -s "$FAULT"

cat <<PLAN
=== GPU Scheduling Incident Plan ===

1. Preflight validation

kubectl get nodes -L nodepool
kubectl get pods -n inference -o wide
kubectl get hpa -n inference
kubectl get deployment vllm-qwen3 -n inference

2. Validate faulty deployment

kubectl apply --dry-run=server -f $FAULT

3. Planned fault injection

kubectl apply -f $FAULT

4. Planned troubleshooting

kubectl get pods -n inference -o wide
kubectl describe pods -n inference -l app=vllm-qwen3
kubectl get events -n inference --sort-by=.lastTimestamp
kubectl describe nodes -l nodepool=gpu

5. Planned rollback

kubectl apply -f $BASELINE

kubectl annotate deployment vllm-qwen3 \
    -n inference ai-infra-lab/incident-

6. Planned recovery validation

kubectl rollout status deployment/vllm-qwen3 \
    -n inference --timeout=1800s

kubectl get pods -n inference -o wide

Verify authenticated inference.
Verify Grafana metrics.
Verify PagerDuty alert resolution.

PLAN

echo "PASS: GPU scheduling incident dry run complete"
echo "PASS: No Kubernetes commands executed"
