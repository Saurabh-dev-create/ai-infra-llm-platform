# Context Length and KV Cache Benchmark

## Objective

Measure the effect of increasing context length
on inference performance and KV cache occupancy.

## Controlled variables

- Model: Qwen3-8B
- GPU: NVIDIA A10G
- Precision: BF16
- Release: v1.0.0
- Concurrency: 4
- Target output tokens: 256
- Measured requests: 50
- Maximum model length: 4096
- Maximum sequences: 4
- Maximum batched tokens: 4096

## Input token targets

- 256
- 1024
- 2048
- 3584

## Metrics

- KV cache occupancy
- GPU framebuffer memory usage
- GPU utilization
- TTFT
- TPOT
- End-to-end latency
- Request queue latency
- Running and waiting requests
- Preemptions
- Prompt and generation throughput
- Prefix cache hit ratio

## Interpretation

Longer prompts increase prefill computation and
KV cache demand.

GPU framebuffer memory may remain relatively stable
because vLLM preallocates its KV cache pool.

Monitor KV cache occupancy independently.

Cache pressure may cause queueing or preemptions.
It does not necessarily cause CUDA OOM.

Record actual token counts and prefix cache behavior.

## Safety

Do not change the baseline model configuration.

Stop experiments on unexpected CUDA OOM,
pod restarts or persistent request failures.

## Status

Offline preparation only.
Actual GPU benchmark execution pending.
