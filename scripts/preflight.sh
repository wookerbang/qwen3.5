#!/usr/bin/env bash
set -euo pipefail

printf '== GPU ==\n'
nvidia-smi --query-gpu=index,name,memory.total,driver_version --format=csv

printf '\n== Docker ==\n'
docker --version
docker compose version

printf '\n== NVIDIA runtime check ==\n'
if docker info 2>/dev/null | grep -qi nvidia; then
  printf 'Docker reports NVIDIA runtime support.\n'
else
  printf 'Docker info did not obviously expose NVIDIA runtime details.\n'
  printf 'If docker compose cannot see GPUs, check nvidia-container-toolkit.\n'
fi

