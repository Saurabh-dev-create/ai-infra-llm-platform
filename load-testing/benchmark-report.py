#!/usr/bin/env python3

import argparse
import json
from pathlib import Path
from datetime import datetime, timezone

import yaml

ROOT = Path(__file__).resolve().parent

parser = argparse.ArgumentParser()
parser.add_argument("files", nargs="+")
parser.add_argument("--allow-mock", action="store_true")
parser.add_argument("--output", required=True)
args = parser.parse_args()

config = yaml.safe_load(
    (ROOT / "profiles/performance-objectives.yaml").read_text()
)

limits = config["objectives"]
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

    if "summary" not in data:
        print("SKIPPED: Unsupported result format:", path.name)
        continue

    s = data["summary"]

    ttft = s["ttft_ms"]["p95"]
    tpot = s["tpot_ms"]["p95"]
    e2e = s["e2e_ms"]["p95"]
    success = s["success_rate_percent"]

    passed = (
        ttft is not None
        and tpot is not None
        and e2e is not None
        and ttft <= limits["ttft_p95_ms"]
        and tpot <= limits["tpot_p95_ms"]
        and e2e <= limits["e2e_p95_ms"]
        and success >= limits["success_rate_percent"]
    )

    rows.append({
        "environment": "MOCK" if is_mock else "UNVERIFIED",
        "profile": s["profile"],
        "concurrency": s["concurrency"],
        "requests": s["total_requests"],
        "ttft": ttft,
        "tpot": tpot,
        "e2e": e2e,
        "rps": s["successful_requests_per_second"],
        "tps": s["output_tokens_per_second"],
        "success": success,
        "objective": "PASS" if passed else "FAIL",
        "source": path.name
    })

if not rows:
    raise SystemExit("No eligible benchmark results")

rows.sort(key=lambda r: (
    r["environment"], r["concurrency"]
))

def fmt(value):
    return "N/A" if value is None else f"{value:.2f}"

lines = [
    "# Inference Benchmark Report",
    "",
    "Generated: " + datetime.now(timezone.utc).isoformat(),
    "",
    "## Intended deployment configuration",
    "",
    "- Model: Qwen3-8B",
    "- GPU: NVIDIA A10G",
    "- Precision: BF16",
    "- Runtime: vLLM v0.34.0",
    "",
    "## Benchmark results",
    "",
    "| Environment | Profile | Concurrency | Requests | "
    "TTFT p95 ms | TPOT p95 ms | E2E p95 ms | "
    "Req/s | Output tokens/s | Success % | Objectives |",
    "|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---|"
]

for r in rows:
    lines.append(
        f"| {r['environment']} | {r['profile']} | "
        f"{r['concurrency']} | {r['requests']} | "
        f"{fmt(r['ttft'])} | {fmt(r['tpot'])} | "
        f"{fmt(r['e2e'])} | {fmt(r['rps'])} | "
        f"{fmt(r['tps'])} | {fmt(r['success'])} | "
        f"{r['objective']} |"
    )

lines.extend([
    "",
    "## Evidence sources",
    ""
])

for r in rows:
    lines.append("- " + r["source"])

lines.extend([
    "",
    "## Limitations",
    "",
    "- Mock results are not actual GPU performance.",
    "- Non-mock environments require independent verification.",
    "- Performance objectives are provisional.",
    "- GPU safety requires server-side evidence.",
    "- Small samples provide limited tail-latency confidence.",
    "- Compare equivalent workloads only.",
    "- Actual infrastructure costs remain unverified.",
    "- Optimal operating concurrency is not yet established."
])

output = Path(args.output)
output.parent.mkdir(parents=True, exist_ok=True)
output.write_text("\n".join(lines) + "\n")

print("PASS: Benchmark report generated")
print("Result rows:", len(rows))
print("Report:", output)
