#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

PROFILES=(
    kv_context_256
    kv_context_1024
    kv_context_2048
    kv_context_3584
)

for profile in "${PROFILES[@]}"; do

    echo "Experiment: $profile"

    ./load-testing/run-native-benchmark.sh \
        "$profile" --dry-run

done

echo "PASS: Context benchmark suite dry-run completed"
