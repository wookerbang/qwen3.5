#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "${ROOT_DIR}"

if [[ -f .env ]]; then
  # shellcheck disable=SC1091
  set -a
  source ./.env
  set +a
fi

HOST_PORT="${HOST_PORT:-8000}"
SERVED_MODEL_NAME="${SERVED_MODEL_NAME:-qwen3.5-9b}"
API_KEY="${API_KEY:-}"

auth_headers=()
if [[ -n "${API_KEY}" ]]; then
  auth_headers=(-H "Authorization: Bearer ${API_KEY}")
fi

curl -sS "http://127.0.0.1:${HOST_PORT}/v1/chat/completions" \
  -H "Content-Type: application/json" \
  "${auth_headers[@]}" \
  -d "{
    \"model\": \"${SERVED_MODEL_NAME}\",
    \"messages\": [
      {\"role\": \"user\", \"content\": \"用一句话介绍你自己\"}
    ],
    \"temperature\": 0.6,
    \"max_tokens\": 256,
    \"extra_body\": {
      \"chat_template_kwargs\": {
        \"enable_thinking\": false
      }
    }
  }"
printf '\n'
