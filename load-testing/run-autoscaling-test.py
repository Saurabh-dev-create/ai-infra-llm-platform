#!/usr/bin/env python3

import argparse
import subprocess
import sys
from pathlib import Path

import yaml

ROOT = Path(__file__).resolve().parent

config = yaml.safe_load(
    (ROOT / "profiles/autoscaling-profiles.yaml").read_text()
)

scenarios = {
    s["name"]: s for s in config["scenarios"]
}

parser = argparse.ArgumentParser()

parser.add_argument(
    "--scenario",
    required=True,
    choices=list(scenarios) + ["all"]
)

parser.add_argument(
    "--base-url",
    default="http://127.0.0.1:8000"
)

parser.add_argument(
    "--execute",
    action="store_true"
)

args = parser.parse_args()

selected = (
    list(scenarios.values())
    if args.scenario == "all"
    else [scenarios[args.scenario]]
)

if args.execute:
    print("WARNING: Live inference load testing")
    print("GPU autoscaling may generate AWS charges.")
    print("Verify GPU capacity and monitoring first.")

    if input("Type AUTOSCALE to confirm: ") != "AUTOSCALE":
        raise SystemExit("Cancelled")

for scenario in selected:

    print("\n=== Scenario:", scenario["name"], "===", flush=True)

    command = [
        sys.executable,
        str(ROOT / "concurrent-load.py"),
        "--profile", "baseline",
        "--base-url", args.base_url,
        "--duration", str(scenario["duration_seconds"]),
        "--concurrency", str(scenario["concurrency"])
    ]

    if not args.execute:
        command.append("--dry-run")

    result = subprocess.run(command)

    if result.returncode != 0:
        raise SystemExit(
            "ERROR: Scenario failed: " + scenario["name"]
        )

    print("PASS:", scenario["name"])

print("\nPASS: Selected autoscaling scenarios completed")

if args.execute:
    print("Review GPU capacity and perform session shutdown.")
else:
    print("Dry run only. No inference traffic generated.")
