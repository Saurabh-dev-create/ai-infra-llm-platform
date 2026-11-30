#!/usr/bin/env python3

import argparse
import json
import math
import sys
import yaml

from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

POLICY = yaml.safe_load(
    (ROOT / "releases/policies/release-acceptance.yaml").read_text()
)

OBJECTIVES = yaml.safe_load(
    (ROOT / POLICY["absolute_objectives"]["source"]).read_text()
)["objectives"]

LIMITS = POLICY["relative_regression_limits"]

METRICS = {
    "ttft_ms": "ttft_p95_ms",
    "tpot_ms": "tpot_p95_ms",
    "e2e_ms": "e2e_p95_ms"
}


def require(condition, message):
    if not condition:
        raise ValueError(message)


def number(value):
    require(
        type(value) in (int, float)
        and math.isfinite(value)
        and value >= 0,
        "Invalid numeric evidence"
    )
    return value


def evaluate(baseline, candidate, synthetic=False):
    failures = []

    try:
        for data, release in [
            (baseline, POLICY["baseline_release"]),
            (candidate, POLICY["candidate_release"])
        ]:
            summary = data["summary"]
            metadata = data["metadata"]

            if synthetic:
                require(
                    metadata["test_environment"] == "synthetic"
                    and metadata["actual_gpu_benchmark"] is False,
                    "Synthetic evidence required"
                )
            else:
                require(
                    metadata["actual_gpu_benchmark"] is True
                    and metadata["test_environment"] == "gpu_lab",
                    "Actual GPU benchmark evidence required"
                )

            require(
                metadata["release"] == release,
                "Incorrect release identity"
            )

            require(
                metadata["gpu_type"] == "NVIDIA A10G",
                "Incorrect GPU type"
            )

            require(
                summary["profile"] == POLICY["benchmark"]["profile"],
                "Incorrect benchmark profile"
            )

            require(
                summary["concurrency"] == POLICY["benchmark"]["concurrency"],
                "Incorrect concurrency"
            )

            require(
                summary["model"] == "qwen3-8b",
                "Incorrect model"
            )

            require(
                summary["test_mode"] == "fixed_count",
                "Fixed request-count benchmark required"
            )

            total = number(summary["total_requests"])
            successful = number(summary["successful_requests"])
            failed = number(summary["failed_requests"])

            require(
                all(x == int(x) for x in [total, successful, failed]),
                "Invalid request counts"
            )

            require(
                total >= POLICY["benchmark"]["minimum_requests_per_release"],
                "Insufficient benchmark requests"
            )

            require(
                successful + failed == total,
                "Inconsistent request counts"
            )

            rate = number(summary["success_rate_percent"])

            require(
                abs(rate - successful / total * 100) <= 0.01,
                "Inconsistent success rate"
            )

            for field in [
                "warmup_completed",
                "runtime_config_verified",
                "authenticated_inference_verified"
            ]:
                require(
                    metadata[field] is True,
                    f"Missing verification: {field}"
                )

            for field in [
                "unexpected_cuda_oom",
                "unexpected_pod_restarts"
            ]:
                if number(metadata[field]) > POLICY["safety"][field]:
                    failures.append(f"{release}: {field}")

            if rate < OBJECTIVES["success_rate_percent"]:
                failures.append(f"{release}: success rate below target")

            for metric, objective in METRICS.items():
                samples = number(summary[metric]["samples"])

                require(
                    0 < samples <= successful,
                    f"Invalid sample count: {metric}"
                )

                value = number(summary[metric]["p95"])

                require(value > 0, f"Invalid latency: {metric}")

                if value > OBJECTIVES[objective]:
                    failures.append(
                        f"{release}: {metric} absolute threshold exceeded"
                    )

            require(
                number(summary["output_tokens_per_second"]) > 0,
                "Invalid throughput evidence"
            )

        b = baseline["summary"]
        c = candidate["summary"]

        require(
            baseline["metadata"]["workload_signature"]
            == candidate["metadata"]["workload_signature"],
            "Workload mismatch"
        )

        require(
            bool(baseline["metadata"]["workload_signature"]),
            "Missing workload signature"
        )

        require(
            b["total_requests"] == c["total_requests"],
            "Different benchmark request counts"
        )

        for metric, objective in METRICS.items():
            old = b[metric]["p95"]
            new = c[metric]["p95"]

            change = (new - old) / old * 100

            limit_key = objective.replace(
                "_ms", "_increase_percent"
            )

            if change > LIMITS[limit_key]:
                failures.append(
                    f"{metric}: regression {change:.2f}%"
                )

        old = b["output_tokens_per_second"]
        new = c["output_tokens_per_second"]

        decrease = (old - new) / old * 100

        if decrease > LIMITS["output_throughput_decrease_percent"]:
            failures.append(
                f"Output throughput decreased {decrease:.2f}%"
            )

    except (KeyError, TypeError, ValueError, ZeroDivisionError) as exc:
        return "INSUFFICIENT_EVIDENCE", [str(exc)]

    if failures:
        return "REJECT", failures

    return "PASS", ["All configured acceptance checks passed"]


def main():
    parser = argparse.ArgumentParser()

    parser.add_argument("baseline")
    parser.add_argument("candidate")
    parser.add_argument("--synthetic", action="store_true")

    args = parser.parse_args()

    try:
        baseline = json.loads(Path(args.baseline).read_text())
        candidate = json.loads(Path(args.candidate).read_text())

        decision, reasons = evaluate(
            baseline, candidate, args.synthetic
        )

    except (OSError, ValueError) as exc:
        decision = "INSUFFICIENT_EVIDENCE"
        reasons = [str(exc)]

    print(json.dumps({
        "decision": decision,
        "reasons": reasons,
        "synthetic_test": args.synthetic,
        "automatic_promotion": False
    }, indent=2))

    return {
        "PASS": 0,
        "REJECT": 1,
        "INSUFFICIENT_EVIDENCE": 2
    }[decision]


if __name__ == "__main__":
    sys.exit(main())
