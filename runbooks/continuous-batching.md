# Continuous Batching Benchmark

## Objective

Evaluate inference throughput and latency under
increasing concurrent request demand.

## Controlled variables

- Model: Qwen3-8B
- GPU: NVIDIA A10G
- Precision: BF16
- Maximum sequences: 4
- Maximum batched tokens: 4096
- Input token target: 256
- Output token target: 128
- Requests per experiment: 100

## Experiment sequence

Concurrency: 1, 2, 4, 8, 16

## Measurements

- Running and waiting requests
- Approximate sequence slot occupancy
- Tokens processed per recorded iteration
- Prompt and generation throughput
- GPU utilization
- KV cache occupancy
- TTFT and TPOT
- Request preemptions

## Interpretation

Determine whether increasing concurrency improves
GPU utilization and token throughput.

Identify when additional demand primarily increases
queueing and latency rather than throughput.

Compare actual token counts across experiments.

Record prefix cache behavior and warmup conditions.

This experiment characterizes continuous batching.
It does not directly compare against a static
batching implementation.

## Status

Offline preparation only.
Live GPU measurements pending.
