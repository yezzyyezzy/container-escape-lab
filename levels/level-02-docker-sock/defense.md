# 第 2 关 · 防御与检测

## 怎么防

**根本办法：不要把 `docker.sock` 挂进容器。** 想在容器里「管理容器」，换成更安全的方式：

- 用需要权限的那个 API 的**专用、受限代理**，而不是把整个 socket 给出去（例如 `docker-socket-proxy`，只放行只读或特定接口）。
- CI 里要构建镜像，用**不需要守护进程**的工具：Kaniko、Buildah、BuildKit rootless。
- 真要调度容器，用正经的编排系统和它的 RBAC，别靠共享 socket。
- 同理，别随便把用户加进宿主机的 `docker` 组——等于给了免密 root。考虑 **rootless Docker**，让守护进程不以 root 跑。

如果无论如何必须挂，至少挂成只读（`:ro` 也拦不住大多数危险操作，所以这只是减轻，不是解决）。

## 怎么发现

- **容器内自查**：`ls -l /var/run/docker.sock` 存在、`docker ps` 能列出别的容器 → 你能控制宿主机 Docker。
- **宿主机侧**：
  ```bash
  docker ps -q | xargs -r docker inspect \
    --format '{{.Name}}: {{range .Mounts}}{{.Source}} {{end}}' | grep docker.sock
  ```
  查哪些容器挂了 socket；Kubernetes 里查挂了 `/var/run/docker.sock` 或 containerd socket 的 Pod。
- **运行时告警**：Falco 有现成规则，对「容器内访问 docker.sock」「容器内启动新容器」告警。

## 一句话总结

能访问 docker.sock = 宿主机 root。要么别挂，要么用受限代理或 rootless/无守护进程方案替代。
