# Inference Queue Saturation and Overload

## Symptoms
- Increasing waiting requests
- Increasing TTFT and end-to-end latency
- HTTP 429 or 503 responses
- Client timeouts
- Reduced successful request throughput

## Investigation

kubectl get pods -n inference -o wide

kubectl get hpa -n inference

kubectl get scaledobjects -n inference

kubectl get nodeclaims

kubectl get backendtrafficpolicy \
  -n envoy-gateway-system

kubectl describe backendtrafficpolicy \
  inference-overload-protection \
  -n envoy-gateway-system

kubectl get httproute -A

## Prometheus investigation

sum(vllm:num_requests_waiting{namespace="inference"})

sum(vllm:num_requests_running{namespace="inference"})

vllm:kv_cache_usage_perc{namespace="inference"}

histogram_quantile(
  0.95,
  sum by(le)(
    rate(vllm:time_to_first_token_seconds_bucket[5m])
  )
)

## Gateway investigation
- Verify policy acceptance and effective configuration
- Inspect upstream active and pending requests
- Inspect circuit breaker overflow counters
- Inspect gateway access logs and response flags
- Distinguish upstream failures from local rejections
- Verify automatic retries are disabled

## Mitigation
- Reduce offered traffic
- Enforce tested concurrency limits
- Reject excess traffic when capacity is exhausted
- Prevent uncontrolled retries
- Scale only within approved GPU capacity

## Recovery
- Waiting requests return to baseline
- Successful inference latency recovers
- Successful throughput remains acceptable
- Unexpected errors and timeouts decline
- Authenticated inference succeeds

## Prevention
- Capacity benchmarks
- Bounded admission policies
- Retry budgets and exponential backoff
- Per-tenant rate limits
- Gateway-aware autoscaling signals
- Regular overload regression tests
