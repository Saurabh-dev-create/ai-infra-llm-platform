#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

MODE="${1:---dry-run}"

if [[ "$MODE" != "--dry-run" ]]; then
    echo "ERROR: Live execution not yet authorized"
    exit 1
fi

run_stage() {
    local stage="$1"
    local profile="$2"
    local duration="$3"

    echo "=== Stage: $stage ==="

    python3 load-testing/concurrent-load.py \
        --profile "$profile" \
        --concurrency 4 \
        --duration "$duration" \
        --dry-run
}

run_stage baseline kv_context_256 180
run_stage moderate kv_context_2048 180
run_stage incident kv_context_3584 480
run_stage recovery kv_context_256 180

echo "PASS: KV cache incident dry run complete"
