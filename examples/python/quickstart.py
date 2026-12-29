#!/usr/bin/env python3
"""Python 3 stdlib quickstart for Flux API Gateway (OpenAI / Anthropic / Gemini).

Usage:
  export FLUX_API_KEY="YOUR_FLUX_API_KEY"
  python3 examples/python/quickstart.py openai
  python3 examples/python/quickstart.py anthropic
  python3 examples/python/quickstart.py gemini

Official SDK one-liner references:
  - OpenAI:    OpenAI(api_key=key, base_url="https://api.tryflux.net/v1")
  - Anthropic: Anthropic(api_key=key, base_url="https://api.tryflux.net")
"""

import json
import os
import sys
import urllib.error
import urllib.request

BASE_URL = os.environ.get("FLUX_BASE_URL", "https://api.tryflux.net").rstrip("/")
API_KEY = os.environ.get("FLUX_API_KEY", "")


def post_json(path: str, headers: dict, payload: dict) -> dict:
    body = json.dumps(payload).encode("utf-8")
    req = urllib.request.Request(
        f"{BASE_URL}{path}",
        data=body,
        headers={"Content-Type": "application/json", **headers},
        method="POST",
    )
    try:
        with urllib.request.urlopen(req, timeout=60) as resp:
            return json.loads(resp.read().decode("utf-8"))
    except urllib.error.HTTPError as exc:
        print(f"HTTP {exc.code}: {exc.read().decode('utf-8', errors='replace')}", file=sys.stderr)
        sys.exit(1)


def main() -> None:
    if not API_KEY:
        print("Missing FLUX_API_KEY environment variable.", file=sys.stderr)
        sys.exit(1)

    mode = sys.argv[1] if len(sys.argv) > 1 else "openai"

    if mode == "openai":
        model = os.environ.get("FLUX_OPENAI_MODEL", "gpt-6.3-astra")
        data = post_json(
            "/v1/chat/completions",
            {"Authorization": f"Bearer {API_KEY}"},
            {"model": model, "messages": [{"role": "user", "content": "Reply with OK."}]},
        )
        print(data["choices"][0]["message"]["content"])
    elif mode == "anthropic":
        model = os.environ.get("FLUX_ANTHROPIC_MODEL", "claude-opus-5-5")
        data = post_json(
            "/v1/messages",
            {"x-api-key": API_KEY, "anthropic-version": "2023-06-01"},
            {"model": model, "max_tokens": 128, "messages": [{"role": "user", "content": "Reply with OK."}]},
        )
        print("".join(b.get("text", "") for b in data.get("content", []) if b.get("type") == "text"))
    elif mode == "gemini":
        model = os.environ.get("FLUX_GEMINI_MODEL", "gemini-4-neon")
        data = post_json(
            f"/v1beta/models/{model}:generateContent",
            {"x-goog-api-key": API_KEY},
            {"contents": [{"parts": [{"text": "Reply with OK."}]}]},
        )
        parts = data.get("candidates", [{}])[0].get("content", {}).get("parts", [])
        print("".join(p.get("text", "") for p in parts))
    else:
        print(f"Unknown mode: {mode}. Use: openai | anthropic | gemini", file=sys.stderr)
        sys.exit(1)


if __name__ == "__main__":
    main()
