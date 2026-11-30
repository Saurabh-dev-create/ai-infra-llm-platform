#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

PROFILE="${1:-baseline}"
BASE_URL="${BASE_URL:-http://127.0.0.1:8000}"
TOKENIZER="${TOKENIZER:-Qwen/Qwen3-8B}"
MODEL="qwen3-8b"

PROFILE_FILE="load-testing/profiles/benchmark-profiles.yaml"
RESULT_DIR="load-testing/results"

if [[ "${2:-}" != "--dry-run" ]]; then
    command -v vllm >/dev/null || {
        echo "ERROR: vLLM benchmark CLI is unavailable."
        exit 1
    }

    : "${VLLM_API_KEY:?Set VLLM_API_KEY before benchmarking}"
    export OPENAI_API_KEY="$VLLM_API_KEY"
fi

CONFIG=$(python3 - "$PROFILE_FILE" "$PROFILE" <<'PY'
import sys
import yaml

with open(sys.argv[1]) as f:
    config = yaml.safe_load(f)

name = sys.argv[2]

if name not in config["profiles"]:
    sys.exit("ERROR: Unknown benchmark profile: " + name)

p = config["profiles"][name]

print(
    p["concurrency"],
    p["input_tokens"],
    p["output_tokens"],
    p["num_requests"]
)
PY
)

read -r CONCURRENCY INPUT OUTPUT REQUESTS <<< "$CONFIG"

mkdir -p "$RESULT_DIR"

TIMESTAMP=$(date -u +%Y%m%dT%H%M%SZ)
FILENAME="${PROFILE}-${TIMESTAMP}.json"

CMD=(
    vllm bench serve
    --backend openai
    --base-url "$BASE_URL"
    --endpoint /v1/completions
    --model "$MODEL"
    --tokenizer "$TOKENIZER"
    --dataset-name random
    --input-len "$INPUT"
    --output-len "$OUTPUT"
    --num-prompts "$REQUESTS"
    --max-concurrency "$CONCURRENCY"
    --request-rate inf
    --percentile-metrics ttft,tpot,itl,e2el,client_queue_time,e2el_including_client_queue
    --metric-percentiles 50,95,99
    --save-result
    --save-detailed
    --result-dir "$RESULT_DIR"
    --result-filename "$FILENAME"
    --metadata "profile=$PROFILE" "gpu=A10G" "concurrency=$CONCURRENCY"
)

echo "=== Benchmark configuration ==="
echo "Profile: $PROFILE"
echo "Concurrency: $CONCURRENCY"
echo "Input tokens: $INPUT"
echo "Output token target: $OUTPUT"
echo "Requests: $REQUESTS"
echo "Result: $RESULT_DIR/$FILENAME"

if [[ "${2:-}" == "--dry-run" ]]; then
    printf '%q ' "${CMD[@]}"
    printf '\n'
    echo "PASS: Dry run completed; no requests submitted."
    exit 0
fi

read -r -p "Type BENCHMARK to start: " CONFIRM
[[ "$CONFIRM" == "BENCHMARK" ]] || exit 1

"${CMD[@]}"
