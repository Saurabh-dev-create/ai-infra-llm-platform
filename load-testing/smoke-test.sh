#!/usr/bin/env bash

set -euo pipefail

BASE_URL="${BASE_URL:-http://127.0.0.1:8000}"
MODEL="${MODEL:-qwen3-8b}"

: "${VLLM_API_KEY:?Set VLLM_API_KEY before running}"

echo "=== TEST 1: Health endpoint ==="

curl -fsS --max-time 10 \
  "$BASE_URL/health"

echo
echo "PASS: Health endpoint"

echo "=== TEST 2: Unauthenticated access ==="

STATUS=$(curl -sS --max-time 10 \
  -o /dev/null \
  -w '%{http_code}' \
  "$BASE_URL/v1/models")

if [[ "$STATUS" != "401" ]]; then
    echo "FAIL: Expected HTTP 401, received $STATUS"
    exit 1
fi

echo "PASS: Unauthorized access rejected"

echo "=== TEST 3: Model discovery ==="

MODELS=$(curl -fsS --max-time 10 \
  -H "Authorization: Bearer $VLLM_API_KEY" \
  "$BASE_URL/v1/models")

echo "$MODELS" | jq .

echo "$MODELS" |
jq -e --arg model "$MODEL" \
  'any(.data[]; .id == $model)' > /dev/null

echo "PASS: Expected model available"

echo "=== TEST 4: Chat completion ==="

PAYLOAD=$(jq -n --arg model "$MODEL" '{
  model: $model,
  messages: [
    {
      role: "user",
      content: "Explain Kubernetes in one sentence."
    }
  ],
  max_tokens: 128,
  temperature: 0,
  chat_template_kwargs: {
    enable_thinking: false
  }
}')

RESPONSE=$(curl -fsS --max-time 180 \
  "$BASE_URL/v1/chat/completions" \
  -H "Authorization: Bearer $VLLM_API_KEY" \
  -H "Content-Type: application/json" \
  -d "$PAYLOAD")

echo "$RESPONSE" | jq .

echo "$RESPONSE" |
jq -e '
  (.choices[0].message.content |
    type == "string" and length > 0)
  and
  (.usage.total_tokens > 0)
' > /dev/null

echo "PASS: Inference and token usage"

echo "=== TEST 5: Prometheus metrics ==="

METRICS=$(curl -fsS --max-time 10 \
  -H "Authorization: Bearer $VLLM_API_KEY" \
  "$BASE_URL/metrics")

if [[ "$METRICS" != *"vllm:"* ]]; then
    echo "FAIL: vLLM metrics not found"
    exit 1
fi

echo "PASS: vLLM metrics available"

echo
echo "=== ALL SMOKE TESTS PASSED ==="
