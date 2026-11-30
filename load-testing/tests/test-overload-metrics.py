import sys
from pathlib import Path

sys.path.insert(
    0, str(Path(__file__).resolve().parents[1])
)

from overload_metrics import summarize_overload


def result(status, success, latency, error=None):
    return {
        "http_status": status,
        "success": success,
        "e2e_ms": latency,
        "error": error
    }


healthy = [
    result(200, True, 800)
    for _ in range(10)
]

report = summarize_overload(healthy)

assert report["overload_candidate_responses"] == 0
assert report["http_status_counts"]["200"] == 10

print("PASS: Healthy traffic")


mixed = (
    healthy
    + [result(429, False, 15, "http_429")] * 3
    + [result(503, False, 20, "http_503")] * 5
    + [result(500, False, 50, "http_500")]
    + [result(None, False, 180000, "timeout")]
)

report = summarize_overload(mixed)

assert report["http_429_count"] == 3
assert report["http_503_count"] == 5
assert report["http_500_count"] == 1
assert report["timeout_count"] == 1

print("PASS: HTTP response classification")


assert report["overload_candidate_responses"] == 8
assert report["overload_candidate_rate_percent"] == 40

print("PASS: Overload response calculation")


assert report["overload_response_latency_ms"]["p95"] == 20
assert report["overload_response_latency_ms"]["samples"] == 8

print("PASS: Rejection latency calculation")


assert report["rejection_origin_verified"] is False

print("PASS: Unverified rejection origin preserved")


report = summarize_overload([])

assert report["overload_candidate_rate_percent"] == 0
assert report["overload_response_latency_ms"]["p95"] is None

print("PASS: Empty result handling")


report = summarize_overload([
    result(200, False, 500, "invalid_or_incomplete_response")
])

assert report["overload_candidate_responses"] == 0
assert report["error_counts"]["invalid_or_incomplete_response"] == 1

print("PASS: HTTP 200 incomplete stream classified as failure")

print("\nPASS: All 7 overload reporting tests")
