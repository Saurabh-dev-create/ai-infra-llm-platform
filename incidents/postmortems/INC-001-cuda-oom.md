# INC-001: CUDA OOM — Model Precision Regression

## Incident summary

- Environment: Production-style AWS EKS lab
- Date: December 1, 2026
- Simulated severity: SEV-1
- Model: Qwen3-8B
- Serving engine: vLLM
- GPU: NVIDIA A10G
- Status: Recovered and validated

## Root cause

A controlled ServingRuntime configuration change replaced
the baseline BF16 precision argument with float32.

KServe reconciled the predictor deployment. The replacement
container failed during model weight allocation because
the FP32 model exceeded available GPU memory.

## Observed failure

- CUDA capacity: 22.30 GiB
- Process GPU memory usage: 22.24 GiB
- PyTorch allocated memory: 21.91 GiB
- Reserved but unallocated: 12.87 MiB
- Available memory: 60.69 MiB
- Failed allocation: 384 MiB
- Exception: torch.OutOfMemoryError
- Container exit code: 1
- Observed restarts: 4
- InferenceService readiness: False

The failure was GPU memory exhaustion, not Kubernetes
container RAM OOMKilled.

## Timeline (UTC)

| Event | Time |
|---|---|
| Fault injection | 20:44:45 |
| CrashLoopBackOff observed | 20:47:13 |
| CUDA OOM exception captured | 20:49:26 |
| Troubleshooting started | 20:50:16 |
| Rollback initiated | 20:50:32 |
| Readiness recovered | 20:55:55 |
| API recovery verified | 20:59:09 |
| Autoscaling restored | 20:59:28 |

## Recovery

Restored the original ServingRuntime specification.
KServe recreated the healthy predictor on the original
GPU node.

- Rollback to readiness: 5m 23s
- Fault injection to readiness: 11m 10s
- Fault injection to API verification: 14m 24s
- Model loading: 235.88 seconds
- Engine initialization: 40.82 seconds
- Recovered GPU memory: 19580 / 23028 MiB
- Authenticated requests: 5/5 HTTP 200
- Unauthorized request: HTTP 401
- Average response latency: 822 ms
- Final container restarts: 0
- KEDA and HPA restored
- No additional GPU capacity observed

## Monitoring

PagerDuty incidents observed around the experiment:

- #39: Inference deployment alert, high urgency, resolved
- #42: InferenceReplicaShortfall, warning
- #44: TargetDown, warning

Prometheus rules returned to inactive state.
The recovered inference scrape target was healthy.

Exact PagerDuty detection latency, alert correlation
and automatic resolution delivery were not fully verified.

## Preventive actions

1. Validate model precision against GPU memory capacity.
2. Add model memory estimation to deployment release gates.
3. Restrict unapproved precision configuration changes.
4. Validate model startup before production traffic migration.
5. Introduce dedicated CUDA OOM application-log alerting.
6. Improve rollback automation and fault-duration safeguards.
7. Evaluate persistent model caching and warm replicas.

These preventive actions are recommendations, not
implemented or validated improvements.

## Limitations

- Controlled lab experiment, not a customer production outage.
- Single-replica architecture intentionally interrupted.
- Exact customer-facing downtime was not measured.
- Dedicated CUDA OOM alerting was not validated.
- Manual rollback was used.
- PagerDuty automatic resolution was partially verified.
- The original standalone incident runner was not used.

## Evidence

Local evidence directory:
incidents/evidence/inc-001/

Raw logs and rollback snapshots are excluded from Git.
