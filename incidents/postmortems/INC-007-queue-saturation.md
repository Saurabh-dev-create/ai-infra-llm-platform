# INC-007 — Queue Saturation and Overload Protection

## Metadata
- Environment: Controlled AI infrastructure lab
- Status: Prepared
- Live tested: No
- Severity: Pending

## Root cause hypothesis
Incoming inference demand exceeds sustainable
GPU processing capacity.

## Business impact
- Slow inference responses: Pending
- Rejected requests: Pending
- Client timeouts: Pending
- Successful throughput: Pending

## Comparison

| Metric | Unprotected | Protected |
|---|---|---|
| Successful requests/sec | Pending | Pending |
| Output tokens/sec | Pending | Pending |
| TTFT p95 | Pending | Pending |
| E2E p99 | Pending | Pending |
| Maximum waiting requests | Pending | Pending |
| HTTP 429 | Pending | Pending |
| HTTP 503 | Pending | Pending |
| Confirmed gateway overflow | Pending | Pending |
| Client timeouts | Pending | Pending |
| CUDA OOM | Pending | Pending |
| Unexpected restarts | Pending | Pending |

## Mitigation
Configure gateway circuit breaker limits and
disable automatic gateway retries.

## Evidence
- Benchmark JSON reports
- Envoy effective configuration
- Gateway access logs and overflow metrics
- Prometheus and Grafana metrics
- PagerDuty incident timeline

## Recovery validation
Pending live execution.

## Preventive actions
- Benchmark-derived concurrency limits
- Controlled load shedding
- Retry backoff and jitter
- Gateway-aware autoscaling
- Per-tenant admission control

## Lessons learned
Pending actual experiment.

## Final V1 validation

Status: Offline validated with prior live benchmark evidence.

- Incident runner dry run passed.
- All seven overload reporting tests passed.
- Previous single-GPU benchmarks demonstrated queue saturation.
- At concurrency 32, peak waiting requests reached 28.
- p95 TTFT reached 33.93 seconds.
- All measured requests completed successfully.
- Envoy overload protection was not applied or live-tested.
- No claim of successful circuit breaker enforcement is made.

Evidence:
- incidents/evidence/inc-007/dry-run.log
- incidents/evidence/remaining-validation.log
- docs/validation/level-7-performance.md
