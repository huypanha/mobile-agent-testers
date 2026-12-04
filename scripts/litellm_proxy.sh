#!/usr/bin/env bash
# Starts the local LiteLLM proxy on 127.0.0.1:4000 for one model.
# Provider keys (GEMINI_API_KEY, DEEPSEEK_API_KEY, OPENROUTER_API_KEY) must
# already be in the environment. A fresh master key is required to boot, and
# is written to GITHUB_ENV as LITELLM_MASTER_KEY for the agent step.
set -euo pipefail
model=${1:?model}
LITELLM_MASTER_KEY="sk-$(openssl rand -hex 32)"
export LITELLM_MASTER_KEY
if [ -n "${GITHUB_ENV:-}" ]; then
  echo "LITELLM_MASTER_KEY=$LITELLM_MASTER_KEY" >> "$GITHUB_ENV"
fi

python3 -m pip install -q --break-system-packages 'litellm[proxy]'
args=(--model "$model" --port 4000)
case "$model" in
  gemini/gemini-4-*) args+=(--reasoning_effort medium) ;;
esac
nohup litellm "${args[@]}" > litellm.log 2>&1 &

ready=0
for _ in $(seq 1 30); do
  if curl -sf -H "Authorization: Bearer $LITELLM_MASTER_KEY" http://127.0.0.1:4000/health/liveliness >/dev/null \
    || curl -sf -H "Authorization: Bearer $LITELLM_MASTER_KEY" http://127.0.0.1:4000/health >/dev/null; then
    ready=1
    break
  fi
  sleep 2
done
if [ "$ready" != 1 ]; then
  echo "::error::LiteLLM proxy did not become healthy"
  tail -n 40 litellm.log || true
  exit 1
fi
echo "LiteLLM proxy is ready on 127.0.0.1:4000"
