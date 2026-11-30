# INC-005 — Model Rollout Regression

## Incident metadata
- Environment: Controlled AI infrastructure lab
- Status: Prepared
- Live tested: No
- Baseline release: v1.0.0
- Candidate release: v1.1.0
- Severity: Pending

## Root cause hypothesis
Increasing maximum context length from 4096
to 8192 tokens may introduce startup or
inference performance regressions.

Actual regression is not guaranteed.

## Performance comparison

| Metric | Baseline | Candidate | After rollback |
|---|---|---|---|
| TTFT p95 | Pending | Pending | Pending |
| TPOT p95 | Pending | Pending | Pending |
| E2E p95 | Pending | Pending | Pending |
| Output tokens/sec | Pending | Pending | Pending |
| Success rate | Pending | Pending | Pending |
| KV cache occupancy | Pending | Pending | Pending |
| CUDA OOM | Pending | Pending | Pending |
| Unexpected restarts | Pending | Pending | Pending |

## Diagnostic evidence
- Actual predictor container arguments
- Model and runtime image identity
- KServe reconciliation status
- Benchmark JSON results
- Release acceptance gate decision
- Prometheus and Grafana metrics
- PagerDuty incident timeline

## Mitigation
Reject the candidate if acceptance checks fail.
Restore release v1.0.0 using the existing
rollback script.

## Recovery validation
- Confirm actual predictor configuration
- Confirm authenticated inference
- Repeat baseline benchmark
- Verify performance recovery
- Verify alert resolution

## Preventive actions
- Performance-based release gates
- Version-controlled runtime configurations
- Reproducible benchmark workloads
- Verified rollback procedures
- Manual release promotion approval

## Lessons learned
Pending live execution.

## Evidence
Pending live execution.
