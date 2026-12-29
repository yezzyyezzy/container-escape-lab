#!/usr/bin/env bash
# =============================================================================
# 一键清理：删除实验产生的容器、镜像、宿主标记/证据文件
# 用法： sudo ./scripts/cleanup.sh          # 清容器 + 证据文件（保留镜像）
#        sudo ./scripts/cleanup.sh --images  # 顺便删掉 alpine / docker:cli 镜像，释放磁盘
# =============================================================================
set -euo pipefail
cd "$(dirname "$0")"
# shellcheck source=lib.sh
. ./lib.sh

require_root
DEL_IMAGES="no"
[ "${1:-}" = "--images" ] && DEL_IMAGES="yes"

step "清理实验容器"
# 本 lab 的容器都用 --rm 运行、正常会自动消失；这里兜底清理所有已停止容器
if docker info >/dev/null 2>&1; then
  stopped="$(docker ps -aq)"
  if [ -n "$stopped" ]; then
    docker rm -f $stopped >/dev/null 2>&1 || true
    ok "已删除残留容器"
  else
    info "没有残留容器"
  fi
else
  warn "Docker daemon 未运行，跳过容器清理"
fi

step "清理宿主上的证据/标记文件"
# 这些文件都是实验过程中由容器或脚本写进宿主的，删掉以恢复现场
rm -f /root/host_proof.txt \
      /root/escape_from_container.txt \
      /root/escape_via_sock.txt \
      /root/escape_via_bind.txt \
      /root/release_agent_pwned.txt \
      /root/cap_escape_pwned.txt 2>/dev/null || true
ok "已删除标记/证据文件"

if [ "$DEL_IMAGES" = "yes" ] && docker info >/dev/null 2>&1; then
  step "删除实验镜像（释放磁盘）"
  docker rmi -f "$ALPINE_IMG" "$DOCKERCLI_IMG" >/dev/null 2>&1 || true
  docker image prune -f >/dev/null 2>&1 || true
  ok "已删除 $ALPINE_IMG 与 $DOCKERCLI_IMG"
else
  info "保留镜像（下次实验可复用）。要释放磁盘请加参数： --images"
fi

ok "清理完成。"
