#!/usr/bin/env bash
# 第 1 关：--privileged 挂宿主机磁盘 —— 起环境
here="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source-path=SCRIPTDIR
# shellcheck source=../../scripts/lib.sh
. "$here/../../scripts/lib.sh"
lab::init_docker
NAME=escape-lab-01

c_ylw "⚠️  这一关会起一个 --privileged 容器，它基本等于给了容器宿主机 root。"
c_ylw "    只在你自己的隔离实验机里跑，别在有用数据的机器上跑。"

$DOCKER rm -f "$NAME" >/dev/null 2>&1 || true
lab::plant_flag 01 priv
# 漏洞点就在 --privileged：没删任何能力、能看到宿主机所有设备。
# 注意：没有把 flag 所在目录挂进来，所以读 flag 必须真的逃逸。
$DOCKER run -d --name "$NAME" --privileged ubuntu:22.04 sleep infinity >/dev/null
c_grn "环境好了。容器名：$NAME"
echo
echo "你的目标：从容器内读到宿主机上的 flag（在容器里直接找是找不到的）。"
echo
echo "进入容器："
echo "    ${SUDO:+sudo }docker exec -it $NAME bash"
echo
echo "抓到 flag 后，回到宿主机验证："
echo "    bash $here/check.sh 'FLAG{...}'"
echo
c_dim "卡住看 $here/hints.md ，想直接看答案看 walkthrough.md"
