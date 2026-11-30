#!/usr/bin/env bash
set -euo pipefail
umask 077

cd "$(dirname "$0")/.."

BASELINE="kubernetes/inference/vllm-deployment.yaml"
FAULT="incidents/manifests/cuda-oom-deployment.yaml"
NAMESPACE="inference"
DEPLOYMENT="vllm-qwen3"
MAX_DURATION=300

if [[ "${1:-}" != "--execute" ]]; then
    echo "INC-001: CUDA OOM precision regression"
    echo "Baseline: $BASELINE"
    echo "Fault: $FAULT"
    echo "Maximum planned fault duration: ${MAX_DURATION}s"
    echo "Dry run only. No Kubernetes changes."
    exit 0
fi

EXPECTED_CONTEXT="arn:aws:eks:ap-south-1:882640845424:cluster/ai-infra-lab"

CONTEXT=$(kubectl config current-context)

if [[ "$CONTEXT" != "$EXPECTED_CONTEXT" ]]; then
    echo "ERROR: Unexpected Kubernetes context"
    exit 1
fi

k() {
    kubectl --context "$EXPECTED_CONTEXT" \
        --request-timeout=15s -n "$NAMESPACE" "$@"
}

echo "=== Preflight checks ==="

k rollout status deployment/"$DEPLOYMENT" --timeout=60s

k get deployment "$DEPLOYMENT" -o json | python3 -c '
import json, sys
d = json.load(sys.stdin)
assert d["spec"]["replicas"] == 1
assert d["status"].get("availableReplicas", 0) == 1
args = d["spec"]["template"]["spec"]["containers"][0]["args"]
assert args[args.index("--dtype") + 1] == "$(MODEL_DTYPE)"
print("PASS: Healthy baseline deployment")
'

DTYPE=$(k get configmap model-config \
    -o jsonpath='{.data.MODEL_DTYPE}')

[[ "$DTYPE" == "bfloat16" ]]

HPAS=$(k get hpa -o name)

if [[ -n "$HPAS" ]]; then
    echo "ERROR: Active HPA detected"
    exit 1
fi

k apply --dry-run=server -f "$FAULT" > /dev/null

echo "PASS: Preflight checks"
echo "WARNING: This experiment may interrupt inference."

read -r -p "Type INJECT-CUDA-OOM to continue: " CONFIRM

[[ "$CONFIRM" == "INJECT-CUDA-OOM" ]] || exit 1

EVIDENCE="incidents/evidence/cuda-oom/$(date -u +%Y%m%dT%H%M%SZ)"
mkdir -p "$EVIDENCE"

capture() {
    local stage="$1"

    k get pods -o wide \
        > "$EVIDENCE/${stage}-pods.txt" 2>&1 || true

    k get deployment "$DEPLOYMENT" -o yaml \
        > "$EVIDENCE/${stage}-deployment.yaml" 2>&1 || true

    k get events --sort-by=.lastTimestamp \
        > "$EVIDENCE/${stage}-events.txt" 2>&1 || true

    k logs -l app=vllm-qwen3 \
        --all-containers=true --tail=300 \
        > "$EVIDENCE/${stage}-logs.txt" 2>&1 || true

    k logs -l app=vllm-qwen3 \
        --all-containers=true --previous --tail=300 \
        > "$EVIDENCE/${stage}-previous-logs.txt" 2>&1 || true
}

rollback() {
    echo "=== RESTORING HEALTHY CONFIGURATION ==="

    if k apply -f "$BASELINE"; then
        k annotate deployment "$DEPLOYMENT" \
            ai-infra-lab/incident- || true
        echo "Baseline manifest restored"
    else
        echo "CRITICAL: Automatic rollback failed"
        echo "Manual recovery required"
        return 1
    fi
}

capture baseline

trap rollback EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

echo "=== INCIDENT SIMULATION BEGINS ==="
date -u | tee "$EVIDENCE/incident-start.txt"

k apply -f "$FAULT"

echo "=== TROUBLESHOOTING BEGINS ==="
date -u | tee "$EVIDENCE/troubleshooting-start.txt"

DEADLINE=$((SECONDS + MAX_DURATION))

while (( SECONDS < DEADLINE )); do
    k get pods -l app=vllm-qwen3 -o wide || true
    sleep 15
done

capture failure

rollback
trap - EXIT INT TERM

echo "=== RECOVERY VALIDATION ==="

kubectl --context "$EXPECTED_CONTEXT" \
    -n "$NAMESPACE" rollout status \
    deployment/"$DEPLOYMENT" --timeout=1800s

capture recovery

date -u | tee "$EVIDENCE/recovery-time.txt"

echo "Evidence directory: $EVIDENCE"
echo "Run authenticated inference smoke test next."
echo "Verify Grafana metrics and PagerDuty resolution."
