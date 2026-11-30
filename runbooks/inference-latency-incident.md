# Inference Latency Incident

## Triggers
- InferenceHighTTFT
- InferenceCriticalTTFT
- InferenceHighTPOT
- InferenceHighE2ELatency

## Investigation

    kubectl get pods -n inference -o wide
    kubectl top pods -n inference
    kubectl logs -n inference <pod> --since=15m
    kubectl get events -n inference --sort-by=.lastTimestamp

## Prometheus metrics

    vllm:time_to_first_token_seconds_bucket
    vllm:request_time_per_output_token_seconds_bucket
    vllm:e2e_request_latency_seconds_bucket
    vllm:request_queue_time_seconds_bucket
    vllm:request_prefill_time_seconds_bucket
    vllm:request_decode_time_seconds_bucket

## Diagnosis
- High TTFT: investigate queue and prefill delays.
- High TPOT: investigate decode performance and contention.
- High E2E: inspect input/output lengths and all request phases.
- Compare recent deployment changes and traffic patterns.
- Compare gateway latency with engine latency.

## Mitigation
- Roll back a confirmed release regression.
- Apply admission control or reduce workload pressure.
- Scale only after checking GPU capacity and quota.

## Recovery
- Run inference smoke test.
- Confirm latency objectives under representative traffic.
- Verify queue and error rates have recovered.
