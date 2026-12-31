#!/usr/bin/env bash
# 第 4 关：一个多余的能力 CAP_SYS_ADMIN —— 起环境
here="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source-path=SCRIPTDIR
# shellcheck source=../../scripts/lib.sh
. "$here/../../scripts/lib.sh"
lab::init_docker
NAME=escape-lab-04

c_ylw "⚠️  这一关的容器不是特权容器，只多加了一个能力 CAP_SYS_ADMIN，就足以逃逸。"
c_ylw "    依赖 cgroup v1；在 cgroup v2 的机器上这条路走不通（也说明 v2 更安全）。"

$DOCKER rm -f "$NAME" >/dev/null 2>&1 || true
lab::plant_flag 04 caps
# 漏洞点：只加了 --cap-add=SYS_ADMIN（seccomp 仍是默认，没关）。flag 没有挂进容器。
$DOCKER run -d --name "$NAME" --cap-add=SYS_ADMIN ubuntu:22.04 sleep infinity >/dev/null
c_grn "环境好了。容器名：$NAME（只比默认多了一个 SYS_ADMIN 能力）"
echo
echo "你的目标：只靠这一个能力，在宿主机上执行命令，把宿主机的 flag 弄出来。"
echo
echo "进入容器："
echo "    ${SUDO:+sudo }docker exec -it $NAME bash"
echo
echo "抓到 flag 后，回宿主机验证："
echo "    bash $here/check.sh 'FLAG{...}'"
echo
c_dim "卡住看 $here/hints.md"
