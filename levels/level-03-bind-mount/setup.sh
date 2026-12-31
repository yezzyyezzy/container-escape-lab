#!/usr/bin/env bash
# 第 3 关：危险的绑定挂载 -v /:/host —— 起环境
here="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source-path=SCRIPTDIR
# shellcheck source=../../scripts/lib.sh
. "$here/../../scripts/lib.sh"
lab::init_docker
NAME=escape-lab-03

c_ylw "⚠️  这一关的容器没有任何特权，只是启动时写了 -v /:/host，就能读写整台宿主机。"
c_ylw "    只在你自己的隔离实验机里跑。"

$DOCKER rm -f "$NAME" >/dev/null 2>&1 || true
lab::plant_flag 03 bind
# 漏洞点：把宿主机根目录原样挂进容器（-v /:/host）。没有 --privileged，没加任何能力。
$DOCKER run -d --name "$NAME" -v /:/host ubuntu:22.04 sleep infinity >/dev/null
c_grn "环境好了。容器名：$NAME（注意：它没有任何特权）"
echo
echo "你的目标：从这个无特权容器读到宿主机上的 flag。"
echo
echo "进入容器："
echo "    ${SUDO:+sudo }docker exec -it $NAME bash"
echo
echo "抓到 flag 后，回宿主机验证："
echo "    bash $here/check.sh 'FLAG{...}'"
echo
c_dim "卡住看 $here/hints.md"
