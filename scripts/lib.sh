#!/usr/bin/env bash
# =============================================================================
# 公共函数库 —— 被各场景脚本 source 使用
# 容器安全教学 lab / container-escape-lab
# =============================================================================
# 约定：所有脚本都假设运行在「一台你拥有 root、可随意破坏的实验虚拟机」上。
# 千万不要在生产机、共享机或别人的机器上运行本 lab。

set -euo pipefail

# ---- 颜色输出（终端可读性）------------------------------------------------
if [ -t 1 ]; then
  C_RED=$'\033[31m'; C_GRN=$'\033[32m'; C_YEL=$'\033[33m'
  C_BLU=$'\033[34m'; C_BOLD=$'\033[1m'; C_OFF=$'\033[0m'
else
  C_RED=""; C_GRN=""; C_YEL=""; C_BLU=""; C_BOLD=""; C_OFF=""
fi

info()  { echo "${C_BLU}[*]${C_OFF} $*"; }
ok()    { echo "${C_GRN}[+]${C_OFF} $*"; }
warn()  { echo "${C_YEL}[!]${C_OFF} $*"; }
err()   { echo "${C_RED}[-]${C_OFF} $*" >&2; }
step()  { echo; echo "${C_BOLD}=== $* ===${C_OFF}"; }

# ---- 使用的小镜像（控制磁盘占用）------------------------------------------
ALPINE_IMG="alpine:latest"       # ~13MB，攻击/受害容器基础镜像
DOCKERCLI_IMG="docker:cli"       # ~225MB，仅场景2需要（容器内要有 docker 客户端）

# 宿主上用于「证明逃逸成功」的标记文件
HOST_PROOF="/root/host_proof.txt"

# ---- 环境前置检查 ----------------------------------------------------------
require_root() {
  if [ "$(id -u)" -ne 0 ]; then
    err "本 lab 需要 root 运行（要启动 dockerd、读写宿主 /root 等）。"
    exit 1
  fi
}

# 确认 Docker daemon 在跑；没跑就后台拉起来（本实验机默认不启动 dockerd）
ensure_docker() {
  if docker info >/dev/null 2>&1; then
    return 0
  fi
  warn "Docker daemon 未运行，正在后台启动 dockerd ..."
  nohup dockerd >/tmp/dockerd.log 2>&1 &
  for _ in $(seq 1 30); do
    if docker info >/dev/null 2>&1; then ok "Docker daemon 已就绪"; return 0; fi
    sleep 1
  done
  err "dockerd 启动超时，请查看 /tmp/dockerd.log"
  exit 1
}

# 确保所需镜像已就绪（镜像已在则跳过，避免重复下载占用磁盘/带宽）
ensure_image() {
  local img="$1"
  if docker image inspect "$img" >/dev/null 2>&1; then
    info "镜像已存在：$img"
  else
    info "拉取镜像：$img"
    docker pull "$img" >/dev/null
    ok "已拉取：$img"
  fi
}

# 在宿主上放一个带随机内容的标记文件；容器若能读到它，就证明越过了隔离边界
plant_host_proof() {
  echo "HOST-SECRET-$(date +%s)-$RANDOM" > "$HOST_PROOF"
  ok "已在宿主写入标记文件 $HOST_PROOF ：$(cat "$HOST_PROOF")"
}

# 检测宿主根文件系统所在的块设备与文件系统类型（场景1挂盘时要用）
host_root_dev() {
  awk '$2=="/"{print $1; exit}' /proc/mounts
}
host_root_fstype() {
  awk '$2=="/"{print $3; exit}' /proc/mounts
}
