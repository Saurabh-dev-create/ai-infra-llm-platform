#!/usr/bin/env bash
set -euo pipefail

echo "=== InferenceService status ==="

kubectl -n inference wait \
    --for=condition=Ready \
    inferenceservice/qwen3-8b \
    --timeout=1800s

kubectl -n inference get inferenceservice qwen3-8b

echo "=== Predictor deployment ==="

kubectl -n inference rollout status \
    deployment/qwen3-8b-predictor \
    --timeout=1800s

echo "=== Running pods ==="

kubectl -n inference get pods -o wide

echo "=== Actual container arguments ==="

kubectl -n inference get pods \
    -l serving.kserve.io/inferenceservice=qwen3-8b \
    -o json | jq '.items[] | {
        pod: .metadata.name,
        containers: [.spec.containers[] | {
            name, image, args
        }]
    }'

echo "=== Recent events ==="

kubectl -n inference get events \
    --sort-by=.lastTimestamp | tail -n 15

echo "Kubernetes health checks completed."
echo "Run inference smoke tests before approving the release."
