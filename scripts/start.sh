#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "${ROOT_DIR}"

if [[ ! -f .env ]]; then
  cp .env.example .env
  printf 'Created .env from .env.example. Review it before production use.\n'
fi

docker compose pull
docker compose up -d

printf 'Service started. Check logs with: bash scripts/logs.sh\n'

