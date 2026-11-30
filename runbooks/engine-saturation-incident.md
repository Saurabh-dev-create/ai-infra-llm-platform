# Inference Engine Saturation

## Triggers
- InferenceQueuePressure
- InferenceQueueSaturation
- InferenceHighKVCacheUsage
- InferenceCriticalKVCacheUsage
- InferenceFrequentPreemptions
- InferenceAdmissionRejections

## Investigation

    kubectl get pods -n inference -o wide
    kubectl get hpa -n inference
    kubectl get events -n inference --sort-by=.lastTimestamp

## Prometheus metrics

    vllm:num_requests_running
    vllm:num_requests_waiting
    vllm:kv_cache_usage_perc
    vllm:num_preemptions_total
    vllm:admission_rejections_total

## Diagnosis
- Determine whether demand exceeds serving capacity.
- Check long prompts and excessive concurrent sequences.
- Correlate KV cache pressure with preemptions.
- Inspect autoscaler limits and pending GPU pods.

## Mitigation
- Apply bounded admission control and backpressure.
- Reduce excessive concurrency.
- Scale within validated capacity and cost limits.
- Avoid unbounded retries and cascading failures.
- Do not enable competing autoscalers.

## Recovery
- Waiting requests return to normal.
- Preemptions and rejections stabilize.
- Latency objectives recover under representative load.
