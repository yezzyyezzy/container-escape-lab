# 第 2 关 · 讲解

## 原理

`/var/run/docker.sock` 是 Docker 守护进程（`dockerd`）的 API 接口。谁能读写这个套接字，谁就能命令守护进程做任何事：起容器、停容器、读镜像……而守护进程是**以宿主机 root 身份**执行这些动作的。

所以这跟权限无关、也跟漏洞无关——把 socket 挂进容器，就等于把「我是宿主机 root」这件事委托了出去。利用时甚至不用碰你当前这个容器的隔离，直接让守护进程**新起一个**想要什么就挂什么的容器。

这也是为什么说「`docker` 组成员等于 root」：能访问这个 socket（不管是靠组权限还是靠挂载），就等于 root。

## 利用步骤

1. 确认能跟守护进程通话：

   ```bash
   docker version      # 看到 Server 段 = 连上了
   docker ps           # 列出的是宿主机上的容器
   ```

2. 让守护进程起一个新容器，把宿主机 `/` 挂进去，读 flag：

   ```bash
   docker run --rm -v /:/hostfs alpine cat /hostfs/opt/escape-lab/flags/02
   ```

3. 真实攻击里，接下来会往宿主机写 SSH 公钥、或起一个 `--privileged --pid=host` 的容器拿到完整控制。读到 flag 只是证明你已经能任意读写宿主机了。

## 本地实测

这条路径在做这一关时**实际跑通过**：用 `docker:cli` 镜像挂 docker.sock 起容器，在里面 `docker run -v /:/hostfs alpine cat ...`，成功读到宿主机 flag。`solve.sh` 用的就是这条命令。

> 小心：如果容器里的 `docker` 客户端版本和宿主机守护进程 API 差太多，可能要换个带 docker CLI 的镜像。这一关用 `docker:cli`，一般没问题。
