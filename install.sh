#!/usr/bin/env bash
# 一键克隆/更新并启动 iptv-clean。
# 用法：
#   curl -fsSL https://raw.githubusercontent.com/OWNER/iptv-clean/main/install.sh | bash
# 或在已克隆目录中执行：
#   ./install.sh
set -euo pipefail

REPO_URL="${REPO_URL:-https://github.com/OWNER/iptv-clean.git}"
INSTALL_DIR="${INSTALL_DIR:-$HOME/iptv-clean}"
WEB_PORT="${WEB_PORT:-1906}"

if [ -d "$INSTALL_DIR/.git" ]; then
  echo "[iptv-clean] 已存在，更新代码：$INSTALL_DIR"
  git -C "$INSTALL_DIR" pull --ff-only
else
  echo "[iptv-clean] 克隆仓库：$REPO_URL -> $INSTALL_DIR"
  git clone "$REPO_URL" "$INSTALL_DIR"
fi

cd "$INSTALL_DIR"
if [ ! -f .env ]; then
  cp .env.example .env
  echo "[iptv-clean] 已生成 .env，请填写 IPTV_URL（也可稍后在控制台“源管理”填写）"
fi

echo "[iptv-clean] 构建并启动容器，控制台端口：$WEB_PORT"
if docker compose version >/dev/null 2>&1; then
  docker compose up -d --build
else
  docker-compose up -d --build
fi

echo
echo "完成后访问：http://<本机IP>:${WEB_PORT}/"
echo "若 IPTV_URL 为空，可进入控制台 → 源管理填写原 IPTV 订阅地址。"
