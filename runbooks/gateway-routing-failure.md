# KServe and Envoy Gateway Routing Failure

## Symptoms

- Customers receive HTTP 404, 500, 503 or 504
- KServe predictor pods remain healthy
- Direct inference succeeds
- Gateway inference fails

## Layer 1: Inference backend

kubectl get inferenceservice -n inference

kubectl get pods -n inference -o wide

kubectl get svc -n inference

kubectl get endpointslice -n inference

Verify authenticated inference directly against
the actual predictor Service.

## Layer 2: Gateway

kubectl get gatewayclass

kubectl get gateway -A

kubectl describe gateway inference-gateway \
  -n envoy-gateway-system

Inspect Accepted and Programmed conditions.

## Layer 3: HTTPRoute

kubectl get httproute -A

kubectl describe httproute inc010-diagnostic-route \
  -n inference

Inspect:
- Parent references
- Listener attachment
- Hostname matching
- Path matching
- Backend Service name and port
- Accepted condition
- ResolvedRefs condition

## Layer 4: Envoy

kubectl get pods -n envoy-gateway-system

kubectl get svc -n envoy-gateway-system

kubectl logs -n envoy-gateway-system \
  deployment/envoy-gateway --since=10m

Discover the actual Envoy data-plane deployment.

Inspect data-plane access logs and response flags
when available.

## Layer 5: Synthetic diagnostics

Compare direct and gateway inference using:

load-testing/gateway-diagnostics.py

HTTP status codes are investigation hints,
not definitive root causes.

## Recovery

Restore the healthy diagnostic HTTPRoute with
the verified predictor Service name and port.

Verify:
- Accepted=True
- ResolvedRefs=True
- Correct hostname
- Healthy backend endpoints
- Successful authenticated inference
- Original KServe-managed route unaffected

Delete only the isolated diagnostic HTTPRoute
after the experiment.

## Prevention

- Validate route references before deployment
- Test hostname and path matching
- Monitor gateway request failures
- Maintain synthetic inference checks
- Monitor backend endpoint availability
- Avoid manually modifying controller-owned routes
