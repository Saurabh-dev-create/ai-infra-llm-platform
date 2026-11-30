# Inference Autoscaling Failure

## Symptoms

- Waiting requests continuously increase
- Inference latency increases
- Desired replica count does not increase
- Additional GPU pods remain Pending
- Karpenter fails to provision additional capacity

## Layer 1: Prometheus

Verify the scaling metric:

sum(vllm:num_requests_waiting{namespace="inference"})

Verify the metric exists and is being scraped.

## Layer 2: KEDA

kubectl get scaledobjects -n inference

kubectl describe scaledobject \
  vllm-queue-autoscaler -n inference

kubectl logs -n keda deployment/keda-operator \
  --since=10m

Inspect scaler errors, fallback status and metric connectivity.

## Layer 3: HPA

kubectl get hpa -n inference

kubectl describe hpa \
  vllm-queue-hpa -n inference

Inspect:
- ScalingActive
- AbleToScale
- ScalingLimited
- Current and desired replicas
- External metric retrieval failures

## Layer 4: Kubernetes scheduler

kubectl get pods -n inference -o wide

kubectl get events -n inference \
  --sort-by=.lastTimestamp

Inspect Pending pod events and GPU requirements.

## Layer 5: Karpenter

kubectl get nodepools

kubectl describe nodepool gpu-inference

kubectl get nodeclaims

kubectl logs -n karpenter deployment/karpenter \
  --since=10m

Inspect:
- NodePool resource limits
- Instance type compatibility
- Availability zone requirements
- NodeClaim conditions
- AWS provisioning errors

## Layer 6: GPU availability

kubectl get nodes -L nodepool

kubectl get daemonsets -A

Verify NVIDIA device plugin readiness and GPU allocatable capacity.

## Recovery

Restore the original ScaledObject or NodePool configuration
after verifying the exact failure.

Verify:
- Scaling metric available
- KEDA scaler healthy
- HPA conditions recovered
- Required GPU capacity available
- Inference replicas Ready
- Authenticated inference successful
- Queue and latency recover

## Prevention

- Monitor scaling signal availability
- Configure safe KEDA fallback behavior
- Validate NodePool capacity limits
- Monitor GPU quotas and provisioning failures
- Maintain overload protection
- Test autoscaling failure recovery regularly
