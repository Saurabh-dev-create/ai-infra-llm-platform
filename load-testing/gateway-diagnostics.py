#!/usr/bin/env python3

import json
import argparse
import os
import sys
import time
import requests


def probe(url, api_key, hostname=None):

    headers = {
        "Authorization": f"Bearer {api_key}"
    }

    if hostname:
        headers["Host"] = hostname

    payload = {
        "model": "qwen3-8b",
        "messages": [{
            "role": "user",
            "content": "Reply with one short sentence."
        }],
        "max_tokens": 64,
        "temperature": 0,
        "chat_template_kwargs": {
            "enable_thinking": False
        }
    }

    started = time.monotonic()

    try:
        response = requests.post(
            url.rstrip("/") + "/v1/chat/completions",
            headers=headers,
            json=payload,
            timeout=(5, 120),
            allow_redirects=False
        )

        valid_inference = False

        if response.status_code == 200:
            try:
                body = response.json()

                content = body["choices"][0][
                    "message"
                ]["content"]

                valid_inference = bool(
                    isinstance(content, str)
                    and content.strip()
                )

            except (ValueError, KeyError, IndexError, TypeError):
                pass

        return {
            "status": response.status_code,
            "valid_inference": valid_inference,
            "latency_ms": round(
                (time.monotonic() - started) * 1000, 2
            ),
            "server": response.headers.get("server")
        }

    except requests.RequestException as exc:
        return {
            "status": None,
            "valid_inference": False,
            "error_type": type(exc).__name__
        }


def classify(direct, gateway):

    if not direct["valid_inference"]:
        return "DIRECT_BACKEND_FAILURE_OR_TEST_ERROR"

    if gateway["valid_inference"]:
        return "GATEWAY_HEALTHY"

    status = gateway.get("status")

    return {
        404: "POSSIBLE_ROUTE_MISMATCH",
        500: "POSSIBLE_BACKEND_REFERENCE_FAILURE",
        503: "POSSIBLE_UPSTREAM_UNAVAILABLE",
        504: "POSSIBLE_UPSTREAM_TIMEOUT",
        401: "AUTHENTICATION_FAILURE",
        403: "ACCESS_DENIED",
        429: "POSSIBLE_OVERLOAD_OR_RATE_LIMIT"
    }.get(status, "GATEWAY_FAILURE_REQUIRES_INVESTIGATION")


def main():

    parser = argparse.ArgumentParser()

    parser.add_argument("--direct-url", required=True)
    parser.add_argument("--gateway-url", required=True)
    parser.add_argument("--hostname", required=True)
    parser.add_argument("--execute", action="store_true")

    args = parser.parse_args()

    if not args.execute:
        print("DRY RUN: Direct and gateway inference comparison")
        print("No HTTP requests executed")
        return 0

    key = os.environ.get("VLLM_API_KEY")

    if not key:
        parser.error("VLLM_API_KEY is required")

    if input("Type DIAGNOSE to continue: ") != "DIAGNOSE":
        return 1

    direct = probe(args.direct_url, key)

    gateway = probe(
        args.gateway_url,
        key,
        args.hostname
    )

    result = {
        "direct": direct,
        "gateway": gateway,
        "classification": classify(direct, gateway),
        "root_cause_verified": False
    }

    print(json.dumps(result, indent=2))

    return 0 if (
        direct["valid_inference"]
        and gateway["valid_inference"]
    ) else 1


if __name__ == "__main__":
    sys.exit(main())
