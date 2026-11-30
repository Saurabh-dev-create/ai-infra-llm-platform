#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

VERSION="${1:-}"

case "$VERSION" in
    v1.0.0|v1.1.0) ;;
    *)
        echo "Usage: $0 {v1.0.0|v1.1.0}"
        exit 1
        ;;
esac

RELEASE="releases/$VERSION"
CONTEXT="$(kubectl config current-context)"

if [[ "$CONTEXT" != "arn:aws:eks:ap-south-1:882640845424:cluster/ai-infra-lab" ]]; then
    echo "ERROR: Unexpected Kubernetes context"
    exit 1
fi

echo "Target release: $VERSION"
echo "Cluster: $CONTEXT"

kubectl -n inference get inferenceservice qwen3-8b
kubectl -n inference get pvc llm-model-cache

for file in model-config servingruntime inferenceservice; do
    kubectl apply --dry-run=server \
        -f "$RELEASE/$file.yaml"
done

echo "WARNING: Release change may cause inference downtime."

read -r -p "Type DEPLOY to continue: " confirmation
[[ "$confirmation" == "DEPLOY" ]] || exit 1

kubectl apply -f "$RELEASE/model-config.yaml"
kubectl apply -f "$RELEASE/servingruntime.yaml"
kubectl apply -f "$RELEASE/inferenceservice.yaml"

kubectl -n inference annotate inferenceservice qwen3-8b \
    ai-infra-lab/release="$VERSION" --overwrite

echo "Release configuration submitted: $VERSION"
echo "Live reconciliation and health verification required."
