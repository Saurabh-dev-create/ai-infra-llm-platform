import importlib.util

from pathlib import Path
from copy import deepcopy

ROOT = Path(__file__).resolve().parents[2]

spec = importlib.util.spec_from_file_location(
    "release_gate",
    ROOT / "scripts/release-gate.py"
)

gate = importlib.util.module_from_spec(spec)
spec.loader.exec_module(gate)


def result(release):
    return {
        "summary": {
            "profile": "configured_capacity",
            "model": "qwen3-8b",
            "concurrency": 4,
            "test_mode": "fixed_count",
            "total_requests": 100,
            "successful_requests": 100,
            "failed_requests": 0,
            "success_rate_percent": 100,
            "output_tokens_per_second": 100,
            "ttft_ms": {"samples": 100, "p95": 600},
            "tpot_ms": {"samples": 100, "p95": 50},
            "e2e_ms": {"samples": 100, "p95": 8000}
        },
        "metadata": {
            "release": release,
            "test_environment": "synthetic",
            "actual_gpu_benchmark": False,
            "gpu_type": "NVIDIA A10G",
            "workload_signature": "synthetic-identical-workload",
            "warmup_completed": True,
            "runtime_config_verified": True,
            "authenticated_inference_verified": True,
            "unexpected_cuda_oom": 0,
            "unexpected_pod_restarts": 0
        }
    }


baseline = result("v1.0.0")
healthy = result("v1.1.0")

tests = [
    ("Healthy release", None, "PASS"),

    ("TTFT regression",
     lambda d: d["summary"]["ttft_ms"].update(p95=850),
     "REJECT"),

    ("Throughput regression",
     lambda d: d["summary"].update(output_tokens_per_second=85),
     "REJECT"),

    ("Absolute latency threshold",
     lambda d: d["summary"]["e2e_ms"].update(p95=16000),
     "REJECT"),

    ("CUDA OOM",
     lambda d: d["metadata"].update(unexpected_cuda_oom=1),
     "REJECT"),

    ("Unexpected restart",
     lambda d: d["metadata"].update(unexpected_pod_restarts=1),
     "REJECT"),

    ("Low success rate",
     lambda d: (
         d["summary"].update(
             successful_requests=98,
             failed_requests=2,
             success_rate_percent=98
         ),
         [d["summary"][m].update(samples=98)
          for m in gate.METRICS]
     ),
     "REJECT"),

    ("Insufficient requests",
     lambda d: d["summary"].update(total_requests=20),
     "INSUFFICIENT_EVIDENCE"),

    ("Missing runtime verification",
     lambda d: d["metadata"].pop("runtime_config_verified"),
     "INSUFFICIENT_EVIDENCE"),

    ("Workload mismatch",
     lambda d: d["metadata"].update(workload_signature="different"),
     "INSUFFICIENT_EVIDENCE")
]

for name, mutate, expected in tests:
    candidate = deepcopy(healthy)

    if mutate:
        mutate(candidate)

    decision, reasons = gate.evaluate(
        baseline, candidate, synthetic=True
    )

    assert decision == expected, (name, decision, reasons)

    print(f"PASS: {name} -> {decision}")

decision, _ = gate.evaluate(
    baseline, healthy, synthetic=False
)

assert decision == "INSUFFICIENT_EVIDENCE"

print("PASS: Synthetic evidence rejected in live mode")
print("PASS: All 11 release gate tests")
