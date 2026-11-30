#!/usr/bin/env python3

import argparse
import json
from pathlib import Path

import yaml

ROOT = Path(__file__).resolve().parent

parser = argparse.ArgumentParser()
parser.add_argument("files", nargs="+")
parser.add_argument("--allow-mock", action="store_true")
args = parser.parse_args()

config = yaml.safe_load(
    (ROOT / "profiles/performance-objectives.yaml").read_text()
)

objectives = config["objectives"]
rows = []

for filename in args.files:

    path = Path(filename)
    data = json.loads(path.read_text())

    is_mock = (
        data.get("test_environment") == "local_mock"
        or data.get("actual_gpu_benchmark") is False
        or "mock" in path.parts
    )

    if is_mock and not args.allow_mock:
        print("SKIPPED: Mock result:", path.name)
        continue

    s = data["summary"]

    measurements = {
        "ttft_p95_ms": s["ttft_ms"]["p95"],
        "tpot_p95_ms": s["tpot_ms"]["p95"],
        "e2e_p95_ms": s["e2e_ms"]["p95"],
        "success_rate_percent": s["success_rate_percent"]
    }

    checks = {}

    for metric, limit in objectives.items():

        value = measurements[metric]

        if value is None:
            checks[metric] = False
        elif metric == "success_rate_percent":
            checks[metric] = value >= limit
        else:
            checks[metric] = value <= limit

    rows.append({
        "file": path.name,
        "environment": "mock" if is_mock else "unverified",
        "profile": s["profile"],
        "concurrency": s["concurrency"],
        "requests": s["total_requests"],
        "output_tokens_per_second": s["output_tokens_per_second"],
        "measurements": measurements,
        "objective_checks": checks,
        "meets_performance_objectives": all(checks.values()),
        "sample_size_sufficient_for_exploration": (
            s["total_requests"]
            >= config["analysis"]["minimum_exploratory_requests"]
        )
    })

if not rows:
    print("No eligible benchmark results.")
    raise SystemExit(0)

rows.sort(key=lambda r: r["concurrency"])

print(json.dumps(rows, indent=2))

print()
print("=== Analysis limitations ===")
print("Performance objectives are provisional.")
print("GPU safety checks require server-side evidence.")
print("Compare only equivalent workload configurations.")
print("Mock results are not GPU performance evidence.")
