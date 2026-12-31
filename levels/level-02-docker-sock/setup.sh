#!/usr/bin/env bash
# 第 2 关：挂载 docker.sock —— 起环境
here="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source-path=SCRIPTDIR
# shellcheck source=../../scripts/lib.sh
. "$here/../../scripts/lib.sh"
lab::init_docker
NAME=escape-lab-02

c_ylw "⚠️  这一关把宿主机的 docker.sock 挂进了容器，等于把宿主机 Docker 的全部控制权交给容器。"
c_ylw "    只在你自己的隔离实验机里跑。"

$DOCKER rm -f "$NAME" >/dev/null 2>&1 || true
lab::plant_flag 02 sock
# 漏洞点：把 /var/run/docker.sock 挂进来，而且容器里带了 docker 客户端。
# 注意：容器本身【不是】特权容器，也没挂 flag 目录。
$DOCKER run -d --name "$NAME" \
  -v /var/run/docker.sock:/var/run/docker.sock \
  docker:cli sleep infinity >/dev/null
c_grn "环境好了。容器名：$NAME（注意：它本身不是特权容器）"
echo
echo "你的目标：从这个普通容器出发，读到宿主机上的 flag。"
echo
echo "进入容器："
echo "    ${SUDO:+sudo }docker exec -it $NAME sh"
echo
echo "抓到 flag 后，回宿主机验证："
echo "    bash $here/check.sh 'FLAG{...}'"
echo
c_dim "卡住看 $here/hints.md"
