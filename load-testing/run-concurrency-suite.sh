#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

MODE="${1:---dry-run}"
COOLDOWN_SECONDS="${COOLDOWN_SECONDS:-30}"

PROFILES=(
    baseline
    light_load
    configured_capacity
    queue_pressure
    high_saturation
    burst_traffic
)

case "$MODE" in
    --dry-run|--execute) ;;
    *)
        echo "Usage: $0 --dry-run|--execute"
        exit 1
        ;;
esac

if [[ "$MODE" == "--execute" ]]; then
    : "${VLLM_API_KEY:?Set VLLM_API_KEY first}"

    command -v vllm >/dev/null || {
        echo "ERROR: vLLM CLI unavailable"
        exit 1
    }

    read -r -p "Type CONCURRENCY to start suite: " CONFIRM
    [[ "$CONFIRM" == "CONCURRENCY" ]] || exit 1
fi

for profile in "${PROFILES[@]}"; do

    echo "================================"
    echo "Experiment: $profile"
    echo "================================"

    if [[ "$MODE" == "--dry-run" ]]; then

        ./load-testing/run-native-benchmark.sh \
            "$profile" --dry-run

    else

        printf 'BENCHMARK\n' | \
            ./load-testing/run-native-benchmark.sh "$profile"

        echo "Cooldown: ${COOLDOWN_SECONDS}s"
        sleep "$COOLDOWN_SECONDS"

    fi

done

echo "PASS: Concurrency suite completed in $MODE mode"
