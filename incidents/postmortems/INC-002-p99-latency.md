# INC-002 — Inference p99 Latency Degradation

## Incident metadata
- Environment: Controlled AI infrastructure lab
- Status: Prepared
- Live tested: No
- Severity: Pending
- Incident start: Pending
- Detection time: Pending
- Recovery time: Pending

## Business impact
- Slow inference requests: Not measured
- Failed requests: Not measured
- Request timeouts: Not measured
- SLO impact: Not measured

## Root cause hypothesis
Sustained request concurrency exceeds the configured
vLLM sequence capacity, increasing queue time and
potentially degrading tail latency.

Actual bottleneck must be confirmed through metrics.

## Performance comparison

| Metric | Baseline | Incident | Recovery |
|---|---|---|---|
| Configured concurrency | 2 | 16 | 2 |
| p50 latency | Pending | Pending | Pending |
| p95 latency | Pending | Pending | Pending |
| p99 latency | Pending | Pending | Pending |
| TTFT p95 | Pending | Pending | Pending |
| TPOT p95 | Pending | Pending | Pending |
| Queue latency | Pending | Pending | Pending |
| Waiting requests | Pending | Pending | Pending |
| GPU utilization | Pending | Pending | Pending |
| KV cache occupancy | Pending | Pending | Pending |
| Requests per second | Pending | Pending | Pending |
| Output tokens per second | Pending | Pending | Pending |
| Request success rate | Pending | Pending | Pending |
| Container restarts | Pending | Pending | Pending |

## Timeline
| UTC timestamp | Event |
|---|---|
| Pending | Healthy baseline established |
| Pending | Concurrency increased |
| Pending | Alert triggered |
| Pending | Troubleshooting started |
| Pending | Bottleneck confirmed |
| Pending | Incoming concurrency reduced |
| Pending | Service performance recovered |
| Pending | Alert resolved |

## Diagnostic evidence
- Load generator benchmark results
- Grafana inference performance dashboard
- Grafana engine saturation dashboard
- DCGM GPU metrics
- Kubernetes pod status and restart counts
- Prometheus alert state
- PagerDuty incident timeline

## Mitigation
Reduce incoming request concurrency and allow
outstanding requests to drain.

## Preventive actions
- Queue-aware KEDA autoscaling
- Karpenter GPU capacity provisioning
- Admission control and bounded queues
- Tail-latency monitoring
- Capacity planning using measured throughput
- Load testing before production releases

## Recovery validation
- p99 latency returns toward baseline
- Request queue returns toward baseline
- Authenticated inference succeeds
- Request success rate recovers
- Alerts resolve

## Lessons learned
Pending actual experiment.

## Evidence
Pending live execution.
