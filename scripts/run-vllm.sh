#!/usr/bin/env bash
set -euo pipefail

MODEL_ID="${MODEL_ID:-Qwen/Qwen3.5-9B}"
SERVED_MODEL_NAME="${SERVED_MODEL_NAME:-qwen3.5-9b}"
VLLM_PORT="${VLLM_PORT:-8000}"
TENSOR_PARALLEL_SIZE="${TENSOR_PARALLEL_SIZE:-4}"
MAX_MODEL_LEN="${MAX_MODEL_LEN:-32768}"
GPU_MEMORY_UTILIZATION="${GPU_MEMORY_UTILIZATION:-0.92}"
MAX_NUM_SEQS="${MAX_NUM_SEQS:-8}"
DTYPE="${DTYPE:-bfloat16}"
ENABLE_THINKING="${ENABLE_THINKING:-1}"
ENABLE_LANGUAGE_MODEL_ONLY="${ENABLE_LANGUAGE_MODEL_ONLY:-1}"
ENABLE_PREFIX_CACHING="${ENABLE_PREFIX_CACHING:-1}"
DISABLE_CUSTOM_ALL_REDUCE="${DISABLE_CUSTOM_ALL_REDUCE:-0}"
API_KEY="${API_KEY:-}"
EXTRA_VLLM_ARGS="${EXTRA_VLLM_ARGS:-}"

args=(
  serve
  "${MODEL_ID}"
  --host
  0.0.0.0
  --port
  "${VLLM_PORT}"
  --served-model-name
  "${SERVED_MODEL_NAME}"
  --tensor-parallel-size
  "${TENSOR_PARALLEL_SIZE}"
  --max-model-len
  "${MAX_MODEL_LEN}"
  --gpu-memory-utilization
  "${GPU_MEMORY_UTILIZATION}"
  --max-num-seqs
  "${MAX_NUM_SEQS}"
  --dtype
  "${DTYPE}"
  --reasoning-parser
  qwen3
)

if [[ "${ENABLE_LANGUAGE_MODEL_ONLY}" == "1" ]]; then
  args+=(--language-model-only)
fi

if [[ "${ENABLE_PREFIX_CACHING}" == "1" ]]; then
  args+=(--enable-prefix-caching)
fi

if [[ "${ENABLE_THINKING}" == "0" ]]; then
  args+=(
    --default-chat-template-kwargs
    '{"enable_thinking": false}'
  )
fi

if [[ "${DISABLE_CUSTOM_ALL_REDUCE}" == "1" ]]; then
  args+=(--disable-custom-all-reduce)
fi

if [[ -n "${API_KEY}" ]]; then
  args+=(
    --api-key
    "${API_KEY}"
  )
fi

if [[ -n "${EXTRA_VLLM_ARGS}" ]]; then
  # shellcheck disable=SC2206
  extra_args=(${EXTRA_VLLM_ARGS})
  args+=("${extra_args[@]}")
fi

printf 'Launching vLLM with args:\n'
printf '  %q' vllm "${args[@]}"
printf '\n'

exec vllm "${args[@]}"
