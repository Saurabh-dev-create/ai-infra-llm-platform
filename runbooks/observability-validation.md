# Observability Runtime Validation

Status: Pending live deployment

## Prometheus
- Verify monitoring pods are healthy.
- Verify 10Gi persistent volume is Bound.
- Verify ServiceMonitor and PodMonitor discovery.
- Check Prometheus targets and scrape errors.
- Validate actual PromQL execution.

## DCGM Exporter
- Verify exporter runs on GPU nodes.
- Verify NVIDIA device access.
- Confirm A10G metric and profiling support.
- Compare GPU memory readings with nvidia-smi.
- Check unsupported metric values.

## vLLM
- Verify /metrics endpoint accessibility.
- Confirm actual counter and histogram suffixes.
- Verify KServe predictor pod label propagation.
- Verify generated container port name.
- Check for duplicate scrape targets.

## Grafana
- Verify automatic discovery of all three dashboards.
- Verify Prometheus datasource connectivity.
- Validate all 38 panels.
- Generate inference traffic and inspect metrics.
- Confirm latency, throughput and KV cache measurements.

## GPU Scale Down
- Verify GPU targets disappear when GPU nodes terminate.
- Distinguish missing metrics from zero utilization.
- Avoid false alerts during intentional scale-down.

## Evidence
- Prometheus targets screenshot.
- GPU dashboard screenshot.
- Inference performance dashboard screenshot.
- Engine saturation dashboard screenshot.
- Actual benchmark measurements.
