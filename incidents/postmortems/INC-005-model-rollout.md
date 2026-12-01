# INC-005: Model Release Regression Protection

## Validation status

Automated release gate validated using 11 synthetic
test scenarios on December 1, 2026.

No new live candidate rollout was performed.

## Release configuration

- Baseline: v1.0.0
- Candidate: v1.1.0
- Proposed change: max-model-len 4096 to 8192
- Model: Qwen3-8B
- Precision: BF16

## Acceptance criteria

- Maximum relative TTFT p95 increase: 20%
- Maximum relative TPOT p95 increase: 20%
- Maximum relative E2E p95 increase: 20%
- Maximum throughput reduction: 10%
- Minimum requests per release: 100
- Unexpected CUDA OOM: 0
- Unexpected pod restarts: 0
- Authenticated inference required
- Actual runtime verification required
- Comparable benchmark workloads required

## Test results

All 11 automated release gate tests passed.

Validated healthy release acceptance, latency regression
rejection, throughput regression rejection, CUDA OOM
rejection, unexpected restart rejection, low success
rate rejection and insufficient evidence handling.

Synthetic evidence was correctly rejected in live mode.

## Final decision

The experimental candidate remains unapproved.
The current healthy 4096-context configuration
was not modified.

## Limitations

- Synthetic release gate tests only.
- Candidate v1.1.0 performance not benchmarked.
- Live regression and rollback not executed.
- Automatic promotion is disabled.
- CI/CD enforcement was not demonstrated.

## Evidence

- releases/policies/release-acceptance.yaml
- releases/tests/test-release-gate.py
- scripts/release-gate.py
- incidents/evidence/inc-005/gate-validation.log
