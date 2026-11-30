# SLO and Error Budget Incident

## Triggers
- Fast burn rate above 14.4x in 1h and 5m windows.
- Slow burn rate above 6x in 6h and 30m windows.
- Minimum observation guards must also be satisfied.

## Investigation
- Open the SLO and Error Budget Grafana dashboard.
- Identify the affected TTFT, TPOT or E2E objective.
- Inspect both burn-rate windows and observation counts.
- Correlate with GPU, latency and saturation dashboards.
- Check recent releases and workload changes.

## Mitigation
- Acknowledge the PagerDuty incident.
- Pause risky releases during active reliability degradation.
- Roll back confirmed regressions.
- Reduce traffic pressure or add approved capacity.

## Recovery
- Confirm both burn-rate windows are recovering.
- Validate representative inference requests.
- Document error-budget impact and corrective actions.

## Limitations
- Objectives are provisional.
- Three-day retention cannot prove 30-day compliance.
- API availability SLI awaits gateway validation.
- Engine histogram observations are not all client requests.
- No traffic means undefined SLI, not perfect reliability.
