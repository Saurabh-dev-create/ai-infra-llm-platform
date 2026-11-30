#!/usr/bin/env python3

import json
import time
from http.server import (
    BaseHTTPRequestHandler,
    ThreadingHTTPServer
)

class Handler(BaseHTTPRequestHandler):

    def do_POST(self):

        if self.path != "/v1/chat/completions":
            self.send_error(404)
            return

        if self.headers.get("Authorization") != "Bearer mock-key":
            self.send_error(401)
            return

        length = int(self.headers.get("Content-Length", 0))
        payload = json.loads(self.rfile.read(length))

        if payload.get("stream") is not True:
            self.send_error(400)
            return

        self.send_response(200)
        self.send_header(
            "Content-Type",
            "text/event-stream; charset=utf-8"
        )
        self.end_headers()

        def send_event(data):
            event = "data: " + json.dumps(data) + "\n\n"
            self.wfile.write(event.encode())
            self.wfile.flush()

        time.sleep(0.05)

        for word in ["Kubernetes", " manages", " containers"]:
            send_event({
                "choices": [{
                    "delta": {"content": word},
                    "finish_reason": None
                }]
            })
            time.sleep(0.02)

        send_event({
            "choices": [{
                "delta": {},
                "finish_reason": "stop"
            }]
        })

        send_event({
            "choices": [],
            "usage": {
                "prompt_tokens": 256,
                "completion_tokens": 3,
                "total_tokens": 259
            }
        })

        self.wfile.write(b"data: [DONE]\n\n")
        self.wfile.flush()

    def log_message(self, *args):
        pass

server = ThreadingHTTPServer(
    ("127.0.0.1", 18000), Handler
)

print("Mock inference server ready", flush=True)
server.serve_forever()
