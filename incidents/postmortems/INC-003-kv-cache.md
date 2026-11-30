# INC-003 — KV Cache Pressure

## Incident metadata
- Environment: Controlled AI infrastructure lab
- Status: Prepared
- Live tested: No
- Severity: Pending

## Root cause hypothesis
Long-context requests increase KV cache demand
while request concurrency remains constant.

Actual saturation and preemption must be confirmed
through runtime metrics.

## Performance comparison

| Metric | Baseline | Moderate | Incident | Recovery |
|---|---|---|---|---|
| Target input tokens | 256 | 2048 | 3584 | 256 |
| Actual input tokens | Pending | Pending | Pending | Pending |
| KV cache occupancy | Pending | Pending | Pending | Pending |
| Preemptions | Pending | Pending | Pending | Pending |
| Prefix cache hit rate | Pending | Pending | Pending | Pending |
| Waiting requests | Pending | Pending | Pending | Pending |
| TTFT p95 | Pending | Pending | Pending | Pending |
| TPOT p95 | Pending | Pending | Pending | Pending |
| p99 latency | Pending | Pending | Pending | Pending |
| Output tokens/sec | Pending | Pending | Pending | Pending |
| GPU memory usage | Pending | Pending | Pending | Pending |
| Request failures | Pending | Pending | Pending | Pending |

## Diagnostic evidence
- vLLM startup KV cache capacity logs
- Grafana engine saturation dashboard
- GPU memory utilization
- Actual request token counts
- Preemption counter changes
- Prefix cache hit ratio
- Prometheus alert state
- PagerDuty notifications

## Mitigation
Reduce request context length and allow
outstanding requests to complete.

## Preventive actions
- Context length admission limits
- Token-aware capacity planning
- KV cache occupancy monitoring
- Preemption monitoring
- Context-length regression benchmarks

## Recovery validation
- KV cache occupancy decreases
- Preemption rate returns toward baseline
- Queue pressure decreases
- Authenticated inference succeeds
- Any triggered alerts resolve

## Lessons learned
Pending actual experiment.

## Evidence
Pending live execution.
