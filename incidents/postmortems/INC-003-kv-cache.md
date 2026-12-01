# INC-003: KV Cache Pressure and Context-Length Impact

## Validation status

Evidence-based review of live Level 7 context benchmarks.
KV cache pressure demonstrated; exhaustion not reproduced.

## Environment

- Qwen3-8B, BF16
- NVIDIA A10G
- vLLM, KServe, AWS EKS
- Maximum model length: 4096
- Maximum concurrent sequences: 4
- Client concurrency: 4
- 50 measured requests per context profile

## Observed results

| Approx input tokens | Peak KV cache % | TTFT p95 ms | Output TPS |
|---:|---:|---:|---:|
| 256 | 7.161 | 250.12 | 103.558 |
| 1024 | 15.345 | 769.81 | 96.833 |
| 2048 | 26.598 | 1404.20 | 89.752 |
| 3584 | 42.967 | 2342.49 | 81.245 |

## Findings

Increasing context length increased sampled KV cache
occupancy and TTFT while reducing output throughput.

Longer prompts require additional prefill computation
and KV cache storage.

The experiment demonstrated:

- Increasing KV cache pressure
- Context-dependent latency degradation
- Reduced inference throughput
- TTFT objective violations at longer contexts

No preemptions were observed in sampled metrics.

## Recommended mitigation

- Enforce model context limits
- Monitor KV cache utilization and preemptions
- Apply token-aware admission control
- Tune batching against workload characteristics
- Evaluate larger GPU capacity when necessary

These are recommended mitigations, not newly
validated fixes in Level 9.

## Limitations

- Actual KV cache exhaustion was not reproduced.
- No KV cache preemption incident was confirmed.
- No separate Level 9 fault injection was performed.
- Increased TTFT cannot be attributed solely to KV cache.
- Prometheus sampling may miss transient peaks.

## Evidence

- docs/validation/level-7-performance.md
- incidents/evidence/restore/context-length-benchmark.log
- incidents/evidence/restore/context-length-prometheus.log
- incidents/evidence/restore/context-length-prometheus.json
- load-testing/results/custom-kv_context_*.json
