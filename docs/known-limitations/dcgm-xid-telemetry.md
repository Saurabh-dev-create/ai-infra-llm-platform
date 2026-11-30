# DCGM XID Telemetry Limitation

## Environment

- GPU: NVIDIA A10G
- NVIDIA driver: 580.178.04
- DCGM Exporter: 4.9.0
- Platform: Amazon EKS
- Status: Open - deferred for V1

## Observed behavior

DCGM_FI_DEV_XID_ERROR is configured in the
exporter metrics CSV but is absent from the
raw Prometheus metrics endpoint.

## Investigation

- Metrics ConfigMap verified.
- Runtime collector configuration verified.
- XID counter enabled.
- Raw exporter endpoint inspected.
- ServiceMonitor metric filtering absent.
- Prometheus scrape target healthy.
- Grafana PromQL query verified.
- dcgmi diagnostic utility unavailable.

## Root cause

The telemetry gap is isolated to the DCGM
collection or exporter layer.

The underlying cause remains unconfirmed.

## Impact

XID-based GPU fault detection is unavailable.

Other GPU telemetry remains operational,
including utilization, memory, temperature,
power and row remapping metrics.

## V1 mitigation

- Preserve the healthy inference workload.
- Explicitly account for missing XID telemetry.
- Do not substitute missing metrics with zero.
- Retain available GPU health monitoring.
- Investigate DCGM compatibility in a future
  controlled maintenance window.
