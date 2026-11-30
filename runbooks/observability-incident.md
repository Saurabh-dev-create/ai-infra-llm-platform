# Observability and Metrics Failure

## Triggers
- DCGMExporterDown
- InferenceMetricsUnavailable

## Investigation

    kubectl get pods -n monitoring -o wide
    kubectl get servicemonitors -A
    kubectl get podmonitors -A
    kubectl get prometheusrules -n monitoring
    kubectl get events -n monitoring --sort-by=.lastTimestamp

## Diagnosis
- Inspect Prometheus target health and scrape errors.
- Verify ServiceMonitor and PodMonitor selectors.
- Verify metrics ports and endpoints.
- Check DCGM access to NVIDIA devices.
- Distinguish intentional GPU shutdown from unexpected failure.
- Missing targets may not produce an up=0 series.

## Mitigation
- Correct confirmed selector or endpoint mismatches.
- Restore failed monitoring components.
- Avoid restarting healthy inference workloads unnecessarily.

## Recovery
- Expected targets are discovered and healthy.
- Metrics are visible in Prometheus and Grafana.
- Verify alert delivery and resolution where appropriate.
