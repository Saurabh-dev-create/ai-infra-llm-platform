#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

if [[ "${1:---dry-run}" != "--dry-run" ]]; then
    echo "ERROR: Live execution not authorized"
    exit 1
fi

cat <<'PLAN'
=== INC-007: Queue Saturation Experiment ===

Preflight:
- Verify lab cluster and authenticated gateway endpoint
- Verify exactly one healthy GPU replica
- Verify autoscaling is disabled
- Verify monitoring and gateway telemetry
- Record effective baseline gateway configuration

Experiment A:
- Baseline without custom overload protection
- Concurrency 4 for 120 seconds
- Concurrency 8 for 180 seconds
- Concurrency 16 for 300 seconds
- Concurrency 32 for 120 seconds
- Recovery at concurrency 4 for 120 seconds

Experiment B:
- Apply validated overload protection policy
- Verify policy acceptance and effective Envoy config
- Repeat identical workload stages

Compare:
- Successful request throughput
- Successful request TTFT and E2E latency
- vLLM waiting requests
- HTTP 429 and 503 responses
- Gateway circuit breaker overflow
- Client timeouts
- GPU utilization and KV cache occupancy

Recovery:
- Stop load generation
- Verify queue drainage
- Verify authenticated inference
- Verify alert resolution
- Restore approved gateway configuration

Cost control:
- Stop inference workloads
- Scale GPU capacity to zero
- Verify actual GPU instance termination

PLAN

echo "PASS: Queue saturation incident dry run complete"
echo "PASS: No AWS or Kubernetes commands executed"
