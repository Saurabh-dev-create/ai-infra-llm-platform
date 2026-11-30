#!/usr/bin/env bash

set -euo pipefail

echo "Opening local inference endpoint"
echo "URL: http://127.0.0.1:8000"
echo "Press Ctrl+C to close the connection"

kubectl -n inference port-forward \
  service/vllm-qwen3 \
  8000:8000 \
  --address 127.0.0.1
