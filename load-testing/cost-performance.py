import argparse
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent

parser = argparse.ArgumentParser()

parser.add_argument(
    "--hourly-price",
    type=float,
    required=True
)

args = parser.parse_args()

price = args.hourly_price

if price <= 0:
    parser.error("Hourly price must be positive")

evidence = (
    ROOT.parent / "incidents/evidence/restore"
)

capacity = json.loads(
    (evidence / "capacity-planning.json").read_text()
)

report = {
    "hourly_instance_price_usd": price,
    "price_verified": False,
    "monthly_hours": 730,
    "annual_hours": 8760,
    "configurations": {}
}

for name in [
    "baseline_seqs4",
    "experimental_seqs8"
]:

    config = capacity[name]

    benchmark = json.loads(
        (
            ROOT / "results" /
            config["source_benchmark"]
        ).read_text()
    )

    summary = benchmark.get(
        "summary", benchmark
    )

    rps = summary[
        "successful_requests_per_second"
    ]

    tps = summary[
        "output_tokens_per_second"
    ]

    cost_per_million_tokens = (
        price * 1_000_000 / (tps * 3600)
    )

    cost_per_1000_requests = (
        price * 1000 / (rps * 3600)
    )

    report["configurations"][name] = {
        "requests_per_second": rps,
        "output_tokens_per_second": tps,
        "cost_per_million_output_tokens_usd":
            cost_per_million_tokens,
        "cost_per_1000_requests_usd":
            cost_per_1000_requests
    }

    print("\n" + "=" * 65)
    print("Configuration:", name)
    print("Requests/sec:", rps)
    print("Output tokens/sec:", tps)

    print(
        "Cost per million output tokens: "
        f"${cost_per_million_tokens:.4f}"
    )

    print(
        "Cost per 1000 requests: "
        f"${cost_per_1000_requests:.4f}"
    )

baseline = report["configurations"][
    "baseline_seqs4"
]

optimized = report["configurations"][
    "experimental_seqs8"
]

reduction = 100 * (
    1 -
    optimized["cost_per_million_output_tokens_usd"]
    /
    baseline["cost_per_million_output_tokens_usd"]
)

report["relative_token_cost_reduction_percent"] = (
    reduction
)

print("\n" + "=" * 65)

print(
    "Relative output token cost reduction: "
    f"{reduction:.2f}%"
)

print("\n=== Monthly infrastructure cost ===")

print(
    f"{'RPS':>6}"
    f"{'Baseline USD':>18}"
    f"{'Optimized USD':>18}"
    f"{'Savings USD':>18}"
)

scenarios = []

for b, o in zip(
    capacity["baseline_seqs4"]["scenarios"],
    capacity["experimental_seqs8"]["scenarios"]
):

    assert b["traffic_rps"] == o["traffic_rps"]

    baseline_cost = (
        b["gpus_with_n_plus_1"] * price * 730
    )

    optimized_cost = (
        o["gpus_with_n_plus_1"] * price * 730
    )

    savings = baseline_cost - optimized_cost

    annual_savings = (
        (
            b["gpus_with_n_plus_1"] -
            o["gpus_with_n_plus_1"]
        ) * price * 8760
    )

    print(
        f"{b['traffic_rps']:>6}"
        f"{baseline_cost:>18,.2f}"
        f"{optimized_cost:>18,.2f}"
        f"{savings:>18,.2f}"
    )

    scenarios.append({
        "traffic_rps": b["traffic_rps"],
        "baseline_monthly_usd": baseline_cost,
        "optimized_monthly_usd": optimized_cost,
        "monthly_savings_usd": savings,
        "annual_savings_usd": annual_savings
    })

report["scenarios"] = scenarios

report["limitations"] = [
    "Illustrative hourly instance price",
    "Not an actual AWS billing report",
    "Identical short-context workload assumed",
    "Linear replica scaling assumed",
    "Continuous operation assumed",
    "Non-GPU infrastructure costs excluded",
    "Experimental configuration not promoted"
]

output = evidence / "cost-performance.json"

output.write_text(
    json.dumps(report, indent=2)
)

print("\nEvidence saved:", output)
print("PASS: Cost-performance analysis completed")
