#!/usr/bin/env bash

set -euo pipefail

cd "$(dirname "$0")/.."

PROMTOOL="${PROMTOOL:-$HOME/.local/bin/promtool}"

echo "=== Preparing Prometheus rules ==="

python3 - <<'PY'
import yaml
from pathlib import Path

monitoring = Path("kubernetes/monitoring")
groups = []
slo_groups = []

for name in ["gpu", "gpu-telemetry", "inference", "engine", "workload"]:

    source = monitoring / "alerts" / f"{name}-alerts.yaml"
    data = yaml.safe_load(source.read_text())
    rules = data["spec"]["groups"]

    groups.extend(rules)

    Path(f"/tmp/{name}-prometheus-rules.yaml").write_text(
        yaml.safe_dump({"groups": rules}, sort_keys=False)
    )

for name in ["slo-recording-rules", "slo-burn-rate-alerts"]:

    source = monitoring / "slo" / f"{name}.yaml"
    data = yaml.safe_load(source.read_text())
    rules = data["spec"]["groups"]

    groups.extend(rules)
    slo_groups.extend(rules)

Path("/tmp/all-prometheus-rules.yaml").write_text(
    yaml.safe_dump({"groups": groups}, sort_keys=False)
)

Path("/tmp/slo-all-rules.yaml").write_text(
    yaml.safe_dump({"groups": slo_groups}, sort_keys=False)
)

alerts = 0
recordings = 0

for group in groups:
    for rule in group["rules"]:

        if "alert" in rule:
            path = Path(rule["annotations"]["runbook"])
            assert path.is_file() and path.stat().st_size > 0
            alerts += 1

        elif "record" in rule:
            recordings += 1

assert alerts == 32, f"Expected 32 alerts, found {alerts}"
assert recordings == 51, f"Expected 51 recording rules, found {recordings}"

print("PASS: 32 alerts and runbook references")
print("PASS: 51 recording rules")

for path in sorted((monitoring / "tests").glob("*-test.yaml")):
    data = yaml.safe_load(path.read_text())

    for filename in data["rule_files"]:
        assert Path(filename).is_file(), f"Missing: {filename}"

print("PASS: All test dependencies available")
PY

echo "=== Native rule validation ==="

"$PROMTOOL" check rules /tmp/all-prometheus-rules.yaml

echo "=== Behavioral regression tests ==="

for test in kubernetes/monitoring/tests/*-test.yaml
do
    echo "Testing: $test"
    "$PROMTOOL" test rules "$test"
done

echo "PASS: Complete monitoring validation"
