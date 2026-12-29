#!/usr/bin/env bash
# =============================================================================
# 一键环境准备：启动 Docker daemon + 拉取实验所需的小镜像
# 用法： sudo ./scripts/setup.sh
# =============================================================================
set -euo pipefail
cd "$(dirname "$0")"
# shellcheck source=lib.sh
. ./lib.sh

require_root
step "准备实验环境"
ensure_docker
ensure_image "$ALPINE_IMG"
ensure_image "$DOCKERCLI_IMG"

step "环境信息"
info "内核：   $(uname -r)"
info "Docker： $(docker --version)"
info "runC：   $(runc --version 2>/dev/null | head -1 || echo '未单独安装 runc CLI')"
info "Cgroup： $(docker info 2>/dev/null | awk -F': ' '/Cgroup Version/{print $2}')"
info "宿主根： $(host_root_dev) ($(host_root_fstype))"

ok "环境已就绪。接下来可运行各场景： scenarios/<name>/run.sh"
echo
echo "可用场景："
echo "  scenarios/01-privileged/run.sh       # --privileged 特权容器逃逸"
echo "  scenarios/02-docker-sock/run.sh      # 挂载宿主 docker.sock 逃逸"
echo "  scenarios/03-caps-and-mounts/run.sh  # 危险绑定挂载 / 多余 capabilities 逃逸"
echo
warn "跑完记得清理：sudo ./scripts/cleanup.sh"
