#!/usr/bin/env python3

import argparse
import json
import math

parser = argparse.ArgumentParser()

parser.add_argument(
    "--hourly-cost", type=float, required=True
)
parser.add_argument(
    "--tokens-per-second", type=float, required=True
)
parser.add_argument(
    "--requests-per-second", type=float, required=True
)
parser.add_argument(
    "--target-rps", type=float, required=True
)
parser.add_argument(
    "--load-fraction", type=float, default=0.70
)
parser.add_argument(
    "--max-nodes", type=int, default=2
)

args = parser.parse_args()

if not (
    args.hourly_cost >= 0
    and args.tokens_per_second > 0
    and args.requests_per_second > 0
    and args.target_rps >= 0
    and 0 < args.load_fraction <= 1
    and args.max_nodes >= 1
):
    parser.error("Invalid capacity or cost parameters")

effective_tps = (
    args.tokens_per_second * args.load_fraction
)

effective_rps = (
    args.requests_per_second * args.load_fraction
)

required_nodes = math.ceil(
    args.target_rps / effective_rps
)

result = {
    "hourly_instance_cost_usd": args.hourly_cost,
    "effective_output_tokens_per_second": effective_tps,
    "effective_requests_per_second_per_node": effective_rps,
    "cost_per_million_output_tokens_usd": round(
        args.hourly_cost * 1000000
        / (effective_tps * 3600), 4
    ),
    "target_requests_per_second": args.target_rps,
    "required_gpu_nodes": required_nodes,
    "configured_max_gpu_nodes": args.max_nodes,
    "within_configured_capacity": (
        required_nodes <= args.max_nodes
    ),
    "estimated_gpu_hourly_cost_usd": round(
        required_nodes * args.hourly_cost, 4
    ),
    "estimated_gpu_daily_cost_usd": round(
        required_nodes * args.hourly_cost * 24, 4
    ),
    "measurement_source": "user_supplied_unverified",
    "cost_scope": "gpu_instances_only"
}

print(json.dumps(result, indent=2))
