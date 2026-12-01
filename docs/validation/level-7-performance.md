# Level 7 - LLM Inference Performance Engineering

Validation date: 2026-12-01

## 1. Environment

- Production-style AWS EKS lab
- NVIDIA A10G GPU on g5.xlarge
- Qwen3-8B, BF16 precision
- vLLM with KServe Standard mode
- Envoy Gateway
- Prometheus, DCGM and PagerDuty
- One GPU per inference replica
- Maximum model length: 4096
- Baseline max-num-seqs: 4
- Experimental max-num-seqs: 8

## 2. Provisional performance objectives

- TTFT p95 <= 1000 ms
- TPOT p95 <= 100 ms
- E2E p95 <= 15000 ms
- Successful requests >= 99%
- At least 100 samples for capacity selection

## 3. Baseline concurrency benchmarks

| Concurrency | Requests | RPS | Output TPS | TTFT p95 ms | TPOT p95 ms | E2E p95 ms | Objectives |
|---:|---:|---:|---:|---:|---:|---:|---|
| 1 | 30 | 0.226 | 28.907 | 96.99 | 34.22 | 4440.54 | PASS (exploratory) |
| 2 | 50 | 0.428 | 54.836 | 135.09 | 36.16 | 4697.85 | PASS (exploratory) |
| 4 | 100 | 0.833 | 106.672 | 275.18 | 37.16 | 4884.26 | PASS |
| 8 | 100 | 0.830 | 106.211 | 5034.75 | 37.18 | 9646.30 | FAIL |
| 16 | 100 | 0.830 | 106.204 | 14677.15 | 37.18 | 19285.09 | FAIL |
| 32 | 128 | 0.830 | 106.269 | 33929.76 | 37.16 | 38569.18 | FAIL |

## 4. Bottleneck investigation

Baseline throughput plateaued near 106 output tokens/sec.
Peak running requests remained at four.
Peak waiting requests increased to 4, 12 and 28
at client concurrency 8, 16 and 32 respectively.

The evidence supports a configured sequence-limit
bottleneck rather than KV cache exhaustion.
No preemptions were observed in sampled metrics.

## 5. Context-length benchmarks

| Approx input tokens | Requests | RPS | Output TPS | TTFT p95 ms | E2E p95 ms |
|---:|---:|---:|---:|---:|---:|
| 256 | 50 | 0.405 | 103.558 | 250.12 | 9531.42 |
| 1024 | 50 | 0.378 | 96.833 | 769.81 | 10246.76 |
| 2048 | 50 | 0.351 | 89.752 | 1404.20 | 11041.99 |
| 3584 | 50 | 0.317 | 81.245 | 2342.49 | 12276.76 |

Peak sampled KV cache occupancy increased
from 7.161% to 42.967% across the context suite.
No preemptions were observed.

## 6. Batching optimization

Changed max-num-seqs from 4 to 8.
No additional GPU was provisioned.

| Concurrency | Baseline TPS | Experimental TPS | Baseline TTFT p95 ms | Experimental TTFT p95 ms |
|---:|---:|---:|---:|---:|
| 4 | 106.672 | 105.581 | 275.18 | 257.68 |
| 8 | 106.211 | 192.688 | 5034.75 | 442.70 |
| 16 | 106.204 | 195.131 | 14677.15 | 5410.40 |

- C8 throughput improvement: 81.42%
- C8 TTFT p95 reduction: 91.21%
- Peak running requests: 4 to 8
- Peak sampled waiting requests: 4 to 0
- Experimental requests: 300/300 successful
- Highest tested objective-compliant concurrency: 4 to 8

## 7. Capacity planning

Planning target: 70% of measured request throughput.
N+1 replica redundancy included.

| Incoming RPS | Baseline GPUs | Experimental GPUs |
|---:|---:|---:|
| 1 | 3 | 2 |
| 5 | 10 | 6 |
| 10 | 19 | 11 |
| 25 | 44 | 25 |
| 50 | 87 | 49 |
| 100 | 173 | 96 |

## 8. Cost-performance analysis

Illustrative hourly instance price: $1.50

Relative output token cost reduction: 44.64%

| RPS | Baseline monthly USD | Experimental monthly USD | Potential savings USD |
|---:|---:|---:|---:|
| 1 | 3,285.00 | 2,190.00 | 1,095.00 |
| 5 | 10,950.00 | 6,570.00 | 4,380.00 |
| 10 | 20,805.00 | 12,045.00 | 8,760.00 |
| 25 | 48,180.00 | 27,375.00 | 20,805.00 |
| 50 | 95,265.00 | 53,655.00 | 41,610.00 |
| 100 | 189,435.00 | 105,120.00 | 84,315.00 |

## 9. Alerting validation

Real benchmark traffic triggered inference latency
and SLO burn-rate alerts.
Warning notification delivery was observed in PagerDuty.
Automatic recovery of these notifications remains
to be verified.

## 10. Rollback and recovery

- Restored max-num-seqs to 4
- Rollback operation duration: 220 seconds
- Predictor Ready with zero restarts
- Existing model cache PVC preserved
- Unauthorized inference: HTTP 401
- Authenticated inference: 5/5 HTTP 200
- Average recovery smoke-test latency: 796.8 ms

## 11. Limitations

- Single-run closed-loop benchmarks
- Approximate input token lengths
- Client latency includes gateway and port-forward path
- Prometheus sampling may miss transient peaks
- Histogram percentiles are estimates
- Sustained-load performance not established
- Multi-replica capacity assumes linear scaling
- Illustrative pricing, not actual billing savings
- Non-GPU infrastructure costs excluded
- Experimental configuration not promoted
- Exact customer-facing rollback downtime not measured

## 12. Conclusion

The lab demonstrated measurable inference performance
improvements through engine configuration tuning
without adding GPU infrastructure.

The four-sequence baseline remains deployed pending
further long-context and sustained-load validation
of the experimental configuration.
