import json
import math
from pathlib import Path

ROOT = Path(__file__).resolve().parent
RESULTS = ROOT / "results"

experiments = {
    "baseline_seqs4":
        "custom-configured_capacity-20261201T171818Z-e667e1c2.json",
    "experimental_seqs8":
        "custom-queue_pressure-20261201T181602Z-a67d40ee.json"
}

TARGET_UTILIZATION = 0.70

traffic_levels = [1, 5, 10, 25, 50, 100]

report = {}

for name, filename in experiments.items():

    path = RESULTS / filename
    data = json.loads(path.read_text())

    summary = data.get("summary", data)

    measured_rps = summary[
        "successful_requests_per_second"
    ]

    assert summary["success_rate_percent"] >= 99
    assert summary["ttft_ms"]["p95"] <= 1000
    assert summary["tpot_ms"]["p95"] <= 100
    assert summary["e2e_ms"]["p95"] <= 15000
    assert summary["total_requests"] >= 100

    safe_rps = measured_rps * TARGET_UTILIZATION

    print("\n" + "=" * 65)
    print("Configuration:", name)
    print("Measured RPS:", measured_rps)
    print("Planning RPS per GPU:", round(safe_rps, 4))
    print("=" * 65)

    print(
        f"{'Traffic RPS':>12}"
        f"{'Serving GPUs':>15}"
        f"{'N+1 GPUs':>12}"
        f"{'GPU-hours/day':>16}"
    )

    scenarios = []

    for traffic in traffic_levels:

        serving = math.ceil(traffic / safe_rps)
        total = serving + 1

        print(
            f"{traffic:>12}"
            f"{serving:>15}"
            f"{total:>12}"
            f"{total * 24:>16}"
        )

        scenarios.append({
            "traffic_rps": traffic,
            "serving_gpus": serving,
            "gpus_with_n_plus_1": total,
            "daily_gpu_hours": total * 24
        })

    report[name] = {
        "source_benchmark": filename,
        "measured_rps": measured_rps,
        "planning_rps_per_gpu": safe_rps,
        "target_utilization": TARGET_UTILIZATION,
        "experimental": name == "experimental_seqs8",
        "scenarios": scenarios
    }

report["limitations"] = [
    "Single-run closed-loop benchmarks",
    "Short-context workload",
    "Linear replica scaling assumed",
    "Multi-GPU capacity not validated",
    "Experimental configuration not promoted",
    "Planning target is not measured GPU utilization"
]

output = (
    ROOT.parent / "incidents/evidence/restore/"
    "capacity-planning.json"
)

output.parent.mkdir(parents=True, exist_ok=True)

output.write_text(json.dumps(report, indent=2))

print("\nEvidence saved:", output)
print("PASS: Capacity planning completed")
