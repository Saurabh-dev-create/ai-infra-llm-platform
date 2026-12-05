# Level 8 — GPU Autoscaling and Cost Optimization

## Validation status

Live autoscaling lifecycle: PASS
Validation date: 2026-12-01 UTC
Environment: Independent production-style AWS EKS lab

## Architecture

- Model: Qwen3-8B
- Precision: BF16
- GPU: NVIDIA A10G
- Instance type: g5.xlarge
- KServe Standard deployment mode
- KEDA: v2.21.1
- Karpenter: v1.15.3
- Prometheus queue-based scaling
- One baseline managed GPU
- One additional dynamic Karpenter GPU
- Planned maximum GPU capacity: two
- Inference replicas: minimum 1, maximum 2
- Queue scaling target: 4 waiting requests per replica
- HPA scale-down stabilization: 300 seconds
- Karpenter consolidation: WhenEmpty, 120 seconds

![KEDA Helm Installation](../screenshots/keda-helm-installation.png)

*Successful Helm deployment of KEDA v2.21.1 as the event-driven autoscaling component of the inference platform.*

## Model storage

Migrated the active KServe predictor from a shared
ReadWriteOnce EBS model cache to an independent
per-replica EmptyDir model cache.

The original model PVC was preserved.

## Live workload

- Concurrency: 16
- Approximate input tokens: 256
- Maximum output tokens: 128
- Planned duration: 1200 seconds
- Actual measured duration: 1209.264 seconds

## Actual benchmark results

| Metric | Result |
|---|---:|
| Total requests | 1362 |
| Successful requests | 1362 |
| Failed requests | 0 |
| Success rate | 100% |
| Requests per second | 1.126 |
| Output tokens per second | 144.167 |
| p50 TTFT | 9625.84 ms |
| p95 TTFT | 14673.75 ms |
| p99 TTFT | 14679.84 ms |
| p95 TPOT | 37.18 ms |
| p95 E2E latency | 19282.16 ms |
| p99 E2E latency | 19290.86 ms |
| HTTP 429 | 0 |
| HTTP 503 | 0 |
| HTTP 500 | 0 |
| Timeouts | 0 |

## Observed autoscaling lifecycle

All timestamps are UTC.

- 19:26:37: Experiment initiated.
- Approximately 19:27:17: HPA requested two replicas.
- Karpenter automatically provisioned an additional GPU.
- Both GPU nodes registered one allocatable GPU each.
- New vLLM container image pull took 311.444 seconds.
- Both inference replicas became Ready.
- Two predictor endpoints were observed.
- 19:47:13: Load experiment completed.
- Approximately 19:51:50: HPA reduced replicas to one.
- 19:54:33: Additional EC2 observed shutting down.
- 20:00:05: Additional node and NodeClaim absent.
- 20:01:41: AWS confirmed additional EC2 terminated.

## Performance comparison

Level 7 single-GPU concurrency-16 throughput:
106.204 output tokens per second.

Level 8 dynamic autoscaling throughput:
144.167 output tokens per second.

Observed throughput improvement: approximately 35.75%.

The Level 8 benchmark includes provisioning and
model initialization periods.

## Scale-down validation

- Additional EC2 instance: terminated.
- Original managed GPU: running.
- Remaining NodeClaims: zero.
- Remaining inference replicas: one.
- InferenceService Ready: True.
- Remaining predictor restarts: zero.

## Validation limitations

- Dedicated two-GPU steady-state benchmark not performed.
- TTFT and E2E latency SLOs remained breached.
- Per-replica traffic distribution not independently measured.
- Graceful scale-down with active requests not validated.
- Actual AWS billing savings not independently measured.
- NodePool limits are not absolute spending guarantees.
- This is a lab, not customer production infrastructure.

## Evidence

Local evidence directory:

incidents/evidence/autoscaling/

Key evidence files:

- live-scaling-timeline.log
- live-scaleup-benchmark.log
- post-load-state.log
- gpu-consolidation.log
- final-scale-down-validation.log
- keda-activation.log
- karpenter-activation.log
- emptydir-inference-validation.log

Raw evidence remains excluded from public Git tracking.

## Conclusion

Successfully demonstrated automatic inference replica
scale-up, dynamic GPU provisioning, model initialization,
successful inference traffic, automatic replica scale-down
and EC2 termination.

GPU capacity lifecycle: 1 -> 2 -> 1.

Next stage: Level 9 — Production incident simulations.
