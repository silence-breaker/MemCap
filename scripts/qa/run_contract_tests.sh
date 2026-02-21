#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT_DIR"

if [ -z "${MEMCAP_API_BASE_URL:-}" ]; then
  echo "请先设置 MEMCAP_API_BASE_URL，例如：http://127.0.0.1:8000" >&2
  exit 1
fi

if [ ! -d ".venv" ]; then
  python3 -m venv .venv
fi

. .venv/bin/activate

if [ "${INSTALL_DEPS:-0}" = "1" ]; then
  pip install -r requirements-dev.txt
fi

MEMCAP_ENABLE_CONTRACT_TESTS=1 pytest -m contract "$@"
