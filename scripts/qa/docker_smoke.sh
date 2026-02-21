#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT_DIR"

cleanup() {
  docker compose down >/dev/null 2>&1 || true
}
trap cleanup EXIT

docker compose up -d --build

CONTAINER_ID="$(docker compose ps -q api)"
if [ -z "$CONTAINER_ID" ]; then
  echo "未获取到 api 容器 ID" >&2
  exit 1
fi

for _ in $(seq 1 60); do
  STATUS="$(docker inspect --format='{{.State.Health.Status}}' "$CONTAINER_ID" 2>/dev/null || true)"
  if [ "$STATUS" = "healthy" ]; then
    break
  fi
  sleep 1
done

STATUS="$(docker inspect --format='{{.State.Health.Status}}' "$CONTAINER_ID" 2>/dev/null || true)"
if [ "$STATUS" != "healthy" ]; then
  docker compose logs --no-color --tail=100 api >&2 || true
  echo "容器健康检查失败，当前状态：$STATUS" >&2
  exit 1
fi

curl -fsS http://127.0.0.1:8000/health >/dev/null
echo "docker_smoke_ok"
