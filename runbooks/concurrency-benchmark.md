# Concurrent Inference Benchmark

## Objective

Identify throughput limits, queue formation and latency
degradation under increasing client concurrency.

## Controlled variables

- Model: Qwen3-8B
- GPU: NVIDIA A10G
- Precision: BF16
- Release: v1.0.0
- Maximum sequences: 4
- Maximum model length: 4096
- Target input tokens: 256
- Target output tokens: 128
- GPU memory utilization: 0.90

## Experiment sequence

1. Concurrency 1
2. Concurrency 2
3. Concurrency 4
4. Concurrency 8
5. Concurrency 16
6. Concurrency 32

## Measurements

- TTFT p50, p95, p99
- TPOT p50, p95, p99
- E2E latency p50, p95, p99
- Request throughput
- Output token throughput
- GPU utilization
- GPU memory usage
- KV cache utilization
- Running and waiting requests
- Queue latency
- Preemptions
- Failed requests

## Interpretation

Identify the concurrency level beyond which throughput
improvements diminish while latency continues increasing.

Do not assume concurrency above four causes CUDA OOM.

Distinguish client-side waiting from server-side queueing.

Check that waiting requests drain between experiments.

Record actual input and output token counts.

## Safety

Stop the suite on unexpected failures, CUDA OOM,
GPU hardware errors or persistent queue accumulation.

Verify workload health between experiments.

## Status

Offline preparation only.
Actual GPU benchmark execution pending.
