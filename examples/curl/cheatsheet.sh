#!/usr/bin/env bash
set -euo pipefail

# Export your key first:
#   export FLUX_API_KEY="YOUR_FLUX_API_KEY"
# Optional backup endpoint:
#   export FLUX_BASE_URL="https://api.fluxrt.com"

BASE_URL="${FLUX_BASE_URL:-https://api.tryflux.net}"
: "${FLUX_API_KEY:?Please set FLUX_API_KEY first}"

echo "=== 1. OpenAI-compatible Chat Completions ==="
curl -sS "${BASE_URL}/v1/chat/completions" \
  -H "Authorization: Bearer ${FLUX_API_KEY}" \
  -H "Content-Type: application/json" \
  -d '{
    "model": "gpt-6.3-astra",
    "messages": [{"role": "user", "content": "Say hello from Flux."}]
  }'
echo

echo "=== 2. Anthropic Messages API ==="
curl -sS "${BASE_URL}/v1/messages" \
  -H "x-api-key: ${FLUX_API_KEY}" \
  -H "anthropic-version: 2023-06-01" \
  -H "Content-Type: application/json" \
  -d '{
    "model": "claude-opus-5-5",
    "max_tokens": 128,
    "messages": [{"role": "user", "content": "Say hello from Flux."}]
  }'
echo

echo "=== 3. Gemini Native Text Generation ==="
curl -sS "${BASE_URL}/v1beta/models/gemini-4-neon:generateContent" \
  -H "x-goog-api-key: ${FLUX_API_KEY}" \
  -H "Content-Type: application/json" \
  -d '{
    "contents": [{"parts": [{"text": "Say hello from Flux."}]}]
  }'
echo

echo "=== 4. Gemini Native Image Generation (Nano Banana) ==="
# Note: Bind your API key to the Google image generation group before calling.
# curl -sS "${BASE_URL}/v1beta/models/gemini-nano-banana-3:generateContent" \
#   -H "x-goog-api-key: ${FLUX_API_KEY}" \
#   -H "Content-Type: application/json" \
#   -d '{"contents":[{"parts":[{"text":"A clean geometric blue icon on white background"}]}],"generationConfig":{"responseModalities":["IMAGE"]}}'
