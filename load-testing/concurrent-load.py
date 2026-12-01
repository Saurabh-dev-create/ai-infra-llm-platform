#!/usr/bin/env python3

import argparse
import json
import math
import os
import time
import uuid
from datetime import datetime, timezone
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor
from overload_metrics import summarize_overload

import requests
import yaml

ROOT = Path(__file__).resolve().parent

parser = argparse.ArgumentParser()
parser.add_argument("--profile", default="baseline")
parser.add_argument(
    "--base-url",
    default="http://127.0.0.1:8000"
)
parser.add_argument("--dry-run", action="store_true")
parser.add_argument("--duration", type=int)
parser.add_argument("--concurrency", type=int)
args = parser.parse_args()

if args.duration is not None and args.duration <= 0:
    parser.error("--duration must be positive")

if args.concurrency is not None and args.concurrency <= 0:
    parser.error("--concurrency must be positive")

config = yaml.safe_load(
    (ROOT / "profiles/benchmark-profiles.yaml").read_text()
)

if args.profile not in config["profiles"]:
    parser.error("Unknown benchmark profile")

profile = config["profiles"][args.profile]
defaults = config["defaults"]

MODEL = config["model"]
CONCURRENCY = args.concurrency or profile["concurrency"]
REQUESTS = profile["num_requests"]
INPUT = profile["input_tokens"]
OUTPUT = profile["output_tokens"]
TIMEOUT = defaults["request_timeout_seconds"]

print(json.dumps({
    "profile": args.profile,
    "model": MODEL,
    "concurrency": CONCURRENCY,
    "requests": REQUESTS if args.duration is None else None,
    "test_mode": "duration" if args.duration else "fixed_count",
    "planned_duration_seconds": args.duration,
    "approximate_input_tokens": INPUT,
    "max_output_tokens": OUTPUT
}, indent=2))

if args.dry_run:
    print("PASS: Dry run; no HTTP requests submitted")
    raise SystemExit(0)

API_KEY = os.environ.get("VLLM_API_KEY")

if not API_KEY:
    raise SystemExit("ERROR: VLLM_API_KEY is required")

if input("Type LOADTEST to start: ") != "LOADTEST":
    raise SystemExit("Cancelled")

URL = args.base_url.rstrip("/") + "/v1/chat/completions"

HEADERS = {
    "Authorization": "Bearer " + API_KEY,
    **({"Host": os.environ["VLLM_HOST_HEADER"]}
       if os.environ.get("VLLM_HOST_HEADER") else {}),
    "Content-Type": "application/json"
}

def run_request(request_id):

    prompt = (
        f"Request {request_id}. "
        + ("Explain Kubernetes infrastructure. " * max(1, INPUT // 6))
    )

    payload = {
        "model": MODEL,
        "messages": [
            {"role": "user", "content": prompt}
        ],
        "max_tokens": OUTPUT,
        "temperature": defaults["temperature"],
        "stream": True,
        "stream_options": {"include_usage": True},
        "chat_template_kwargs": {
            "enable_thinking": defaults["enable_thinking"]
        }
    }

    start = time.perf_counter()
    first_token = None
    last_token = None
    usage = {}
    status = None
    done = False
    finish_reason = None

    result = {
        "request_id": request_id,
        "success": False
    }

    try:
        with requests.post(
            URL,
            headers=HEADERS,
            json=payload,
            stream=True,
            timeout=(10, TIMEOUT)
        ) as response:

            status = response.status_code
            response.raise_for_status()

            for line in response.iter_lines(
                chunk_size=1,
                decode_unicode=True
            ):
                if not line or not line.startswith("data:"):
                    continue

                data = line[5:].strip()

                if data == "[DONE]":
                    done = True
                    break

                event = json.loads(data)

                if event.get("error"):
                    raise ValueError("Streaming API error")

                if event.get("usage"):
                    usage = event["usage"]

                for choice in event.get("choices", []):

                    if choice.get("finish_reason"):
                        finish_reason = choice["finish_reason"]

                    delta = choice.get("delta", {})

                    if delta.get("content"):
                        now = time.perf_counter()

                        if first_token is None:
                            first_token = now

                        last_token = now

        if not done or first_token is None:
            raise ValueError("Incomplete or empty stream")

        result["success"] = True

    except requests.exceptions.Timeout:
        result["error"] = "timeout"

    except requests.exceptions.HTTPError:
        result["error"] = f"http_{status}"

    except requests.exceptions.RequestException:
        result["error"] = "connection_or_stream_error"

    except ValueError:
        result["error"] = "invalid_or_incomplete_response"

    result["http_status"] = status
    result["finish_reason"] = finish_reason
    result["e2e_ms"] = (
        time.perf_counter() - start
    ) * 1000

    result["ttft_ms"] = (
        (first_token - start) * 1000
        if first_token is not None else None
    )

    result["prompt_tokens"] = usage.get("prompt_tokens")
    result["completion_tokens"] = usage.get("completion_tokens")

    tokens = result["completion_tokens"]

    result["tpot_ms"] = (
        (last_token - first_token) * 1000 / (tokens - 1)
        if tokens and tokens > 1
        and first_token is not None
        and last_token is not None
        else None
    )

    return result

def percentile(values, p):
    if not values:
        return None

    values = sorted(values)
    index = max(0, math.ceil(len(values) * p / 100) - 1)

    return round(values[index], 2)

def latency_summary(results, key):
    values = [
        r[key] for r in results
        if r.get(key) is not None
    ]

    return {
        "samples": len(values),
        "p50": percentile(values, 50),
        "p95": percentile(values, 95),
        "p99": percentile(values, 99)
    }

print("Starting warmup...")

for i in range(defaults["warmup_requests"]):
    result = run_request(f"warmup-{i}")

    if not result["success"]:
        raise SystemExit(
            "ERROR: Warmup failed: " + result["error"]
        )

print("Starting measured workload...")

start = time.perf_counter()

with ThreadPoolExecutor(max_workers=CONCURRENCY) as pool:
    if args.duration is None:
        results = list(pool.map(run_request, range(REQUESTS)))
    else:
        deadline = start + args.duration

        def duration_worker(worker_id):
            worker_results = []
            sequence = 0

            while time.perf_counter() < deadline:
                request_id = f"{worker_id}-{sequence}"
                worker_results.append(run_request(request_id))
                sequence += 1

            return worker_results

        results = [
            result
            for batch in pool.map(
                duration_worker, range(CONCURRENCY)
            )
            for result in batch
        ]

REQUESTS = len(results)

if REQUESTS == 0:
    raise SystemExit("ERROR: No measured requests completed")

duration = time.perf_counter() - start

successful = [r for r in results if r["success"]]
failed = [r for r in results if not r["success"]]

token_counts = [
    r["completion_tokens"] for r in successful
    if r["completion_tokens"] is not None
]

summary = {
    "profile": args.profile,
    "model": MODEL,
    "concurrency": CONCURRENCY,
    "total_requests": REQUESTS,
    "test_mode": "duration" if args.duration else "fixed_count",
    "planned_duration_seconds": args.duration,
    "successful_requests": len(successful),
    "failed_requests": len(failed),
    "duration_seconds": round(duration, 3),
    "success_rate_percent": round(
        100 * len(successful) / REQUESTS, 2
    ),
    "successful_requests_per_second": round(
        len(successful) / duration, 3
    ),
    "output_tokens_per_second": (
        round(sum(token_counts) / duration, 3)
        if successful and len(token_counts) == len(successful)
        else None
    ),
    "ttft_ms": latency_summary(successful, "ttft_ms"),
    "tpot_ms": latency_summary(successful, "tpot_ms"),
    "e2e_ms": latency_summary(successful, "e2e_ms")
}

summary["overload"] = summarize_overload(results)

output_dir = ROOT / "results"
output_dir.mkdir(exist_ok=True)

timestamp = datetime.now(timezone.utc).strftime(
    "%Y%m%dT%H%M%SZ"
)

filename = output_dir / (
    f"custom-{args.profile}-{timestamp}-{uuid.uuid4().hex[:8]}.json"
)

filename.write_text(json.dumps({
    "summary": summary,
    "requests": results
}, indent=2))

print(json.dumps(summary, indent=2))
print("Results saved:", filename)

raise SystemExit(1 if failed else 0)
