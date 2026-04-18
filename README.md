# Qwen3.5-9B Deployment for 4 x RTX 4090

This repository is prepared for a single-node deployment of `Qwen/Qwen3.5-9B` on `4 x RTX 4090` with `vLLM`, exposed as an OpenAI-compatible API.

The default setup is intentionally conservative:

- `tensor_parallel_size=4`
- `max_model_len=32768`
- `gpu_memory_utilization=0.92`
- `language_model_only=1` to skip the vision encoder for text-only service

These defaults are meant to boot reliably first. After the service is stable, tune `.env`.

## Why the default image is nightly

The official Qwen model card for `Qwen/Qwen3.5-9B` explicitly says Qwen3.5 requires `vLLM` from the main branch and shows `--reasoning-parser qwen3`. Because of that, this repo defaults to:

`vllm/vllm-openai:nightly`

If a newer stable `vLLM` release is already confirmed in your environment, you can change `VLLM_IMAGE` in `.env` to a stable tag.

## Server prerequisites

Run these on the server before starting:

```bash
nvidia-smi
docker --version
docker compose version
```

You also need NVIDIA Container Toolkit correctly installed so Docker can see the GPUs.

## Files

- `compose.yaml`: container definition
- `.env.example`: all tunable parameters
- `scripts/run-vllm.sh`: actual `vllm serve` launcher
- `scripts/start.sh`: pull image and start
- `scripts/stop.sh`: stop service
- `scripts/logs.sh`: follow logs
- `scripts/test-api.sh`: send a test request
- `scripts/preflight.sh`: basic host-side checks

## Quick start on the server

```bash
cp .env.example .env
```

Edit `.env` if needed. The most common changes are:

- `HF_TOKEN`: if the server needs Hugging Face auth
- `HF_CACHE_DIR`: move model cache to a large local SSD
- `HOST_PORT`: change exposed port
- `VLLM_PORT`: normally keep this at `8000`
- `MAX_MODEL_LEN`: lower this first if you hit OOM
- `ENABLE_THINKING=0`: disable reasoning output by default

Then run:

```bash
bash scripts/preflight.sh
bash scripts/start.sh
```

Follow logs:

```bash
bash scripts/logs.sh
```

Test the API:

```bash
bash scripts/test-api.sh
```

## API endpoint

After startup, the service exposes:

`http://<server-ip>:8000/v1`

If you change `HOST_PORT`, use that port instead.

The served model name defaults to:

`qwen3.5-9b`

## Example client request

If you want to disable thinking per request without changing server defaults:

```bash
curl http://127.0.0.1:8000/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d '{
    "model": "qwen3.5-9b",
    "messages": [
      {"role": "user", "content": "用一句话介绍你自己"}
    ],
    "temperature": 0.6,
    "max_tokens": 256,
    "extra_body": {
      "chat_template_kwargs": {
        "enable_thinking": false
      }
    }
  }'
```

## Tuning notes

- If startup OOMs, reduce `MAX_MODEL_LEN` from `32768` to `16384`.
- If throughput is unstable, reduce `MAX_NUM_SEQS`.
- If you see multi-GPU communication issues on consumer cards, set `DISABLE_CUSTOM_ALL_REDUCE=1`.
- If you later need multimodal support, set `ENABLE_LANGUAGE_MODEL_ONLY=0`.
