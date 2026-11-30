# Baseline Inference Benchmark

## Objective

Establish normal inference performance before introducing
concurrency, context pressure or configuration changes.

## Environment

- GPU: NVIDIA A10G
- Instance: g5.xlarge
- Model: Qwen3-8B
- Precision: BF16
- vLLM: v0.34.0
- Release: v1.0.0
- Maximum model length: 4096
- Maximum sequences: 4
- Maximum batched tokens: 4096
- GPU memory utilization: 0.90
- Tensor parallelism: 1

## Preconditions

- GPU node Ready
- Inference workload Ready
- Model loading completed
- Smoke test passed
- Prometheus scrape targets healthy
- DCGM GPU metrics available
- vLLM metrics available
- Grafana dashboards operational
- Benchmark authentication verified

## Execution sequence

1. Record idle GPU memory and utilization.
2. Record model startup duration.
3. Verify inference API health.
4. Execute warmup requests.
5. Execute baseline native benchmark.
6. Execute baseline custom benchmark.
7. Collect client and server metrics.
8. Repeat benchmark to assess consistency.
9. Save actual results and screenshots.
10. Stop GPU workloads and scale GPU nodes to zero.

## Client metrics

- TTFT p50, p95, p99
- TPOT p50, p95, p99
- End-to-end latency p50, p95, p99
- Successful requests per second
- Output tokens per second
- Request success and failure rates

## Server metrics

- GPU utilization
- GPU framebuffer memory usage
- GPU temperature and power
- KV cache utilization
- Running and waiting requests
- Request queue latency
- Preemptions
- Prompt and generation token throughput

## Validation criteria

- No unexpected request failures
- No CUDA OOM
- No unexpected pod restarts
- All required metrics available
- Actual token usage recorded
- Client and server measurements correlated

## Limitations

Initial 30-request tests are exploratory.
Larger samples are required for reliable tail latency.
Mock results must not be reported as GPU performance.
Native benchmark dependencies and arguments require
runtime verification.
Native and custom workloads must be reported separately.

## Status

Offline preparation only.
Actual GPU benchmark execution pending.
