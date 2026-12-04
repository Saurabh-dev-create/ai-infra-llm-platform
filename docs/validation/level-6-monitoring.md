# Level 6 — Monitoring, Observability and Incident Management

Validation date: 2026-11-30
Environment: AWS EKS, ap-south-1
Project type: Independent production-style infrastructure lab

## Validated components

- Prometheus monitoring stack deployed.
- 25 of 25 scrape targets healthy at scrape validation.
- NVIDIA A10G GPU telemetry collected through DCGM.
- vLLM inference and engine metrics collected.
- Four Grafana dashboards with 50 provisioned panels.
- 32 custom alerting rules validated.
- 51 SLO recording rules validated.
- All 83 custom rules loaded and healthy.
- All 10 behavioral regression test suites passed.
- Seven permanent custom PrometheusRule resources deployed.
- PagerDuty warning and critical routing verified.
- Synthetic critical incident lifecycle successfully tested.
- Temporary synthetic alert removed after testing.
- KServe predictor healthy with zero container restarts
  at final monitoring checkpoint.

## PagerDuty validation

- Incident #4: KubeCPUOvercommit, low urgency.
- Incident #5: GPUXIDTelemetryUnavailable, low urgency.
- Incident #6: Synthetic lifecycle test, high urgency.
- Incident #6 resolved following Prometheus condition clearance.

## Engineering issues identified and corrected

1. Incorrect vLLM Prometheus scrape job selector.
2. Missing XID telemetry detection.
3. Validation script manifest inventory mismatch.
4. Prometheus live rule verification filename filter.
5. Grafana dashboard provisioning and access verification.

## Known limitations

- XID hardware telemetry remains unavailable.
- Missing XID telemetry is explicitly monitored.
- Three-day Prometheus retention cannot establish
  full 30-day SLO compliance.
- Scrape failure alerts do not cover all target
  disappearance scenarios.
- KubeCPUOvercommit remains an outstanding warning.
- TPOT recording rules verified through Prometheus;
  final dashboard screenshot pending.
- Critical notification lifecycle was a synthetic test,
  not an actual GPU hardware failure.
- Performance and SLO thresholds remain provisional
  until benchmark validation.
- Single GPU replica does not provide high availability.
- PagerDuty trial availability is time limited.

## Next milestone

Level 7 — GPU inference performance benchmarking.


## Additional Grafana Monitoring Evidence

### Inference Execution Breakdown

![Inference Execution Breakdown](../screenshots/inference-execution-metrics.png)

*Monitoring prefill latency, decode latency, request queue latency and completed requests per second.*

### Engine Admission Control

![Engine Admission Control](../screenshots/engine-admission-metrics.png)

*Engine-level monitoring of prefix cache activity, admission rejections, queue latency and request slot occupancy.*

