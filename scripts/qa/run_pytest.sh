#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT_DIR"

if [ ! -d ".venv" ]; then
  python3 -m venv .venv
fi

. .venv/bin/activate

if [ "${INSTALL_DEPS:-0}" = "1" ]; then
  pip install -r requirements-dev.txt
fi

pytest "$@"
