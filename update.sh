#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"
echo "[iptv-clean] 拉取最新代码"
git pull --ff-only

echo "[iptv-clean] 重建并启动"
if docker compose version >/dev/null 2>&1; then
  docker compose up -d --build
else
  docker-compose up -d --build
fi

echo "[iptv-clean] 当前容器状态："
docker compose ps || docker-compose ps
