# GPU Memory and CUDA OOM

## Triggers
- GPUHighMemoryUsage
- CUDA out-of-memory errors
- Inference container restarts

## Investigation

    kubectl get pods -n inference -o wide
    kubectl describe pod -n inference <pod>
    kubectl logs -n inference <pod> --previous
    kubectl exec -n inference <pod> -- nvidia-smi

## Prometheus metrics

    DCGM_FI_DEV_FB_USED_BYTES
    DCGM_FI_DEV_FB_CAPACITY_BYTES
    vllm:kv_cache_usage_perc
    vllm:num_requests_waiting

## Diagnosis
- Distinguish CUDA OOM from Kubernetes OOMKilled.
- Check model weights, context length and concurrent sequences.
- High GPU memory allocation alone is normal for vLLM.
- Correlate memory usage with errors, queue growth and restarts.

## Mitigation
- Reduce incoming concurrency.
- Roll back recent model or runtime configuration changes.
- Evaluate lower context length or max-num-seqs.
- Do not increase GPU memory utilization blindly.

## Recovery
- No unexpected restarts or CUDA OOM errors.
- Successful inference smoke test.
- Latency and queue return to acceptable levels.
