#!/usr/bin/env bash
# 容器逃逸闯关 —— 各关卡脚本共用的函数
# 只在你自己的隔离实验机（完整虚拟机或 OrbStack 机器）里用。
set -euo pipefail

# 关卡运行时状态（flag、容器名记录）放这里。可用环境变量覆盖。
LAB_STATE="${LAB_STATE:-/opt/escape-lab}"

c_red() { printf '\033[31m%s\033[0m\n' "$*"; }
c_grn() { printf '\033[32m%s\033[0m\n' "$*"; }
c_ylw() { printf '\033[33m%s\033[0m\n' "$*"; }
c_dim() { printf '\033[2m%s\033[0m\n' "$*"; }

# 选出能用的 docker 命令（直接用，或 sudo）。全程用 $DOCKER 调用。
# DOCKER / SUDO 由各关脚本 source 本文件后使用，这里单独检查时会被误判为未用。
# shellcheck disable=SC2034
lab::init_docker() {
  if docker info >/dev/null 2>&1; then DOCKER="docker"; SUDO="";
  elif command -v sudo >/dev/null 2>&1 && sudo docker info >/dev/null 2>&1; then DOCKER="sudo docker"; SUDO="sudo";
  else
    c_red "连不上 Docker 守护进程。请先确认 docker 已安装并在运行（OrbStack 里机器已启动）。"
    exit 1
  fi
}

# 宿主机根文件系统所在的块设备和类型（逃逸时要用到）
lab::host_dev()    { findmnt -no SOURCE / 2>/dev/null || echo /dev/vda; }
lab::host_fstype() { findmnt -no FSTYPE / 2>/dev/null || echo ext4; }

lab::flag_path() { echo "$LAB_STATE/flags/$1"; }

# 生成一个随机 flag，写到宿主机上只有 root 能读的位置。
# 关键：漏洞容器【不会】把这个路径挂进去，所以必须真的逃逸到宿主机才读得到。
lab::plant_flag() {
  local level="$1" prefix="$2" fp rnd
  fp="$(lab::flag_path "$level")"
  rnd="$(head -c 6 /dev/urandom | od -An -tx1 | tr -d ' \n')"
  ${SUDO} mkdir -p "$LAB_STATE/flags"
  echo "FLAG{${prefix}_${rnd}}" | ${SUDO} tee "$fp" >/dev/null
  ${SUDO} chmod 700 "$LAB_STATE/flags"; ${SUDO} chmod 600 "$fp"
  c_dim "（flag 已放到宿主机 $fp，普通容器里读不到）"
}

# 比对提交的 flag 和宿主机上的真 flag
lab::check_flag() {
  local level="$1" submitted="$2" fp real
  fp="$(lab::flag_path "$level")"
  if ! ${SUDO} test -f "$fp"; then
    c_red "没找到这一关的 flag，先跑 setup.sh 起环境。"; return 2
  fi
  real="$(${SUDO} cat "$fp")"
  submitted="$(echo "$submitted" | tr -d ' \t\r\n')"
  if [ "$submitted" = "$real" ]; then
    c_grn "✅ 通关！你拿到的 flag 正确：$real"
    c_grn "   说明你真的从容器逃到了宿主机。接着看 walkthrough.md 和 defense.md。"
    return 0
  else
    c_red "❌ 还不对。你提交的是：$submitted"
    c_ylw "   提示：flag 在宿主机上，不在容器里。卡住就看 hints.md。"
    return 1
  fi
}
