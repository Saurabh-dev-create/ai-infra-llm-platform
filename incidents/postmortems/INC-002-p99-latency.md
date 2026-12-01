# INC-002: Inference Latency and Queue Saturation

## Validation status

Evidence-based review of live Level 7 experiments.
No separate incident injection was performed in Level 9.

## Environment

- AWS EKS, KServe, vLLM
- Qwen3-8B, BF16, NVIDIA A10G
- Baseline max-num-seqs: 4
- Maximum context length: 4096

## Observed performance degradation

| Metric | Concurrency 4 | Concurrency 32 |
|---|---:|---:|
| TTFT p95 ms | 275.18 | 33929.76 |
| E2E p95 ms | 4884.26 | 38569.18 |
| Output tokens/sec | 106.672 | 106.269 |
| Peak waiting requests | 0 | 28 |
| Peak running requests | 4 | 4 |

## Root cause

The configured sequence limit constrained concurrent
execution. Additional requests accumulated in the queue,
increasing TTFT and end-to-end latency while throughput
remained approximately constant.

Sampled metrics did not indicate KV cache exhaustion.

## Experimental mitigation

Increased max-num-seqs from 4 to 8.

At client concurrency 8:

- Throughput: 106.211 to 192.688 tokens/sec
- Throughput improvement: 81.42%
- TTFT p95: 5034.75 to 442.70 ms
- TTFT p95 reduction: 91.21%
- Peak waiting requests: 4 to 0
- No additional GPU provisioned

All 300 experimental requests succeeded.

## Monitoring

Live benchmark traffic triggered inference latency
and SLO burn-rate alerts. PagerDuty warning delivery
was observed during Level 7.

## Recovery

Restored max-num-seqs to 4.
Rollback operation duration: 220 seconds.
Authenticated smoke test: 5/5 HTTP 200.
Average recovery latency: 796.8 ms.

## Preventive actions

- Queue-based autoscaling
- Workload-specific batching configuration
- Admission control and backpressure
- Capacity planning against latency objectives
- Performance regression release gates

## Limitations

- Reused Level 7 live benchmark evidence.
- This report quantifies p95 degradation.
- Separate p99 incident injection was not performed.
- Experimental batching configuration was not promoted.
- Sustained long-context performance remains unvalidated.

## Evidence

- docs/validation/level-7-performance.md
- incidents/evidence/restore/concurrency-c8-c16-c32-benchmark.log
- incidents/evidence/restore/batching-seqs8-benchmark.log
- load-testing/results/
