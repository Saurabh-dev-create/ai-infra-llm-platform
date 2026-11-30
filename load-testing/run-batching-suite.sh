#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

for concurrency in 1 2 4 8 16; do

    profile="batching_c${concurrency}"

    echo "Experiment: $profile"

    ./load-testing/run-native-benchmark.sh \
        "$profile" --dry-run

done

echo "PASS: Batching suite dry-run completed"
