#!/usr/bin/env bash
#
# Start the OGX stack defined in run-config/ogx-dev-run.yaml.
#
# Every variable below has a default and can be overridden from the caller's
# environment, e.g.:
#
#   INFERENCE_URL=http://192.168.64.1:11434 ./start-stack.sh
#
# Values are exported only to the ogx process started by this script; the
# calling shell is left untouched. Extra arguments are forwarded to `ogx run`.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Run config
OGX_RUN_CONFIG="${OGX_RUN_CONFIG:-${SCRIPT_DIR}/run-config/ogx-dev-run.yaml}"

# Disable TLS enforcement (local development only)
OGX_INSECURE="${OGX_INSECURE:-true}"

# Inference: Ollama
INFERENCE_URL="${INFERENCE_URL:-http://localhost:11434}"

# Inference: vLLM (OpenAI-compatible endpoint)
VLLM_ENDPOINT="${VLLM_ENDPOINT:-http://localhost:8080/v1}"
VLLM_APITOKEN="${VLLM_APITOKEN:-fake}"

# Web search
BING_API_KEY="${BING_API_KEY:-}"

# Storage
LOCAL_STORAGE_DIR="${LOCAL_STORAGE_DIR:-${HOME}/.ogx/distributions/ogx-dev-stack}"
SQLITE_STORAGE_DIR="${SQLITE_STORAGE_DIR:-${LOCAL_STORAGE_DIR}/storage}"

export INFERENCE_URL VLLM_ENDPOINT VLLM_APITOKEN BING_API_KEY \
  LOCAL_STORAGE_DIR SQLITE_STORAGE_DIR

if ! command -v uv >/dev/null 2>&1; then
  echo "error: uv is not installed (https://docs.astral.sh/uv/)" >&2
  exit 1
fi

if [[ ! -f "${OGX_RUN_CONFIG}" ]]; then
  echo "error: run config not found: ${OGX_RUN_CONFIG}" >&2
  exit 1
fi

mkdir -p "${LOCAL_STORAGE_DIR}" "${SQLITE_STORAGE_DIR}"

run_args=("${OGX_RUN_CONFIG}")
if [[ "${OGX_INSECURE}" == "true" ]]; then
  run_args+=("--insecure")
fi

cd "${SCRIPT_DIR}"
exec uv run ogx run "${run_args[@]}" "$@"
