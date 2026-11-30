#!/usr/bin/env bash
set -euo pipefail
umask 077

cd "$(dirname "$0")/.."

BASE_URL="http://127.0.0.1:8000"
MODE="${1:---dry-run}"

if [[ "$MODE" != "--dry-run" && "$MODE" != "--execute" ]]; then
    echo "Usage: $0 [--dry-run|--execute]"
    exit 1
fi

run_stage() {
    local stage="$1"
    local concurrency="$2"
    local duration="$3"

    echo "=== Stage: $stage ==="

    local args=(
        --profile light_load
        --base-url "$BASE_URL"
        --concurrency "$concurrency"
        --duration "$duration"
    )

    if [[ "$MODE" == "--dry-run" ]]; then
        python3 load-testing/concurrent-load.py \
            "${args[@]}" --dry-run
    else
        date -u | tee "$EVIDENCE/${stage}-start.txt"

        python3 load-testing/concurrent-load.py \
            "${args[@]}" \
            2>&1 | tee "$EVIDENCE/${stage}-output.txt"

        date -u | tee "$EVIDENCE/${stage}-end.txt"
    fi
}

if [[ "$MODE" == "--dry-run" ]]; then
    run_stage baseline 2 180
    run_stage incident 16 480
    run_stage recovery 2 180
    echo "PASS: Incident dry run complete"
    exit 0
fi

EXPECTED_CONTEXT="arn:aws:eks:ap-south-1:882640845424:cluster/ai-infra-lab"

[[ "$(kubectl config current-context)" == "$EXPECTED_CONTEXT" ]]

k() {
    kubectl --context "$EXPECTED_CONTEXT" \
        --request-timeout=15s -n inference "$@"
}

: "${VLLM_API_KEY:?Export VLLM_API_KEY first}"

echo "=== Preflight checks ==="

k rollout status deployment/vllm-qwen3 --timeout=60s

k get deployment vllm-qwen3 -o json | python3 -c '
import json, sys
d = json.load(sys.stdin)
assert d["spec"]["replicas"] == 1
assert d["status"].get("availableReplicas", 0) == 1
print("PASS: Single healthy inference replica")
'

[[ -z "$(k get hpa -o name)" ]]

if kubectl --context "$EXPECTED_CONTEXT" \
    get crd scaledobjects.keda.sh >/dev/null 2>&1; then
    [[ -z "$(k get scaledobjects -o name)" ]]
fi

curl --fail --silent --show-error \
    --max-time 10 "$BASE_URL/health"

echo
echo "WARNING: This experiment introduces inference overload."

read -r -p "Type INJECT-LATENCY to continue: " CONFIRM

[[ "$CONFIRM" == "INJECT-LATENCY" ]]

EVIDENCE="incidents/evidence/p99-latency/$(date -u +%Y%m%dT%H%M%SZ)"

mkdir -p "$EVIDENCE"

run_stage baseline 2 180

echo "=== INCIDENT SIMULATION BEGINS ==="

echo "=== TROUBLESHOOTING BEGINS ==="

echo "Inspect Grafana and PagerDuty from another session."

INCIDENT_RC=0

run_stage incident 16 480 || INCIDENT_RC=$?

echo "Incident load stage exit code: $INCIDENT_RC"

echo "=== MITIGATION: REDUCING CONCURRENCY ==="

run_stage recovery 2 180

echo "=== RECOVERY VALIDATION ==="

k get pods -o wide | tee "$EVIDENCE/recovery-pods.txt"

echo "Evidence directory: $EVIDENCE"
echo "Compare baseline, incident and recovery metrics."
echo "Verify alert delivery and resolution."
