from collections import Counter
import math


def percentile(values, p):
    if not values:
        return None

    values = sorted(values)

    index = max(
        0,
        math.ceil(len(values) * p / 100) - 1
    )

    return round(values[index], 3)


def summarize_overload(results):

    statuses = Counter(
        str(r["http_status"])
        if r.get("http_status") is not None
        else "no_response"
        for r in results
    )

    errors = Counter(
        r.get("error", "unknown")
        for r in results
        if not r["success"]
    )

    rejected = [
        r for r in results
        if r.get("http_status") in (429, 503)
        and not r["success"]
    ]

    rejection_latency = [
        r["e2e_ms"]
        for r in rejected
        if r.get("e2e_ms") is not None
    ]

    total = len(results)

    return {
        "http_status_counts": dict(statuses),
        "error_counts": dict(errors),

        "http_429_count": statuses["429"],
        "http_503_count": statuses["503"],
        "http_500_count": statuses["500"],

        "timeout_count": errors["timeout"],

        "overload_candidate_responses": len(rejected),

        "overload_candidate_rate_percent": (
            round(100 * len(rejected) / total, 2)
            if total else 0
        ),

        "overload_response_latency_ms": {
            "samples": len(rejection_latency),
            "p50": percentile(rejection_latency, 50),
            "p95": percentile(rejection_latency, 95),
            "p99": percentile(rejection_latency, 99)
        },

        "rejection_origin_verified": False
    }
