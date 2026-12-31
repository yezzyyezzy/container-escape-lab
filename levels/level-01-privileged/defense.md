# 第 1 关 · 防御与检测

闯关是为了理解，真正要会的是这一节。

## 怎么防

**最重要的一条：不要用 `--privileged`。** 绝大多数场景根本不需要它，它只是图省事。

- 真需要某个能力，就按需加单个 capability，而不是全开：
  `docker run --cap-drop=ALL --cap-add=NET_ADMIN ...`
- 需要碰某个设备，只映射那一个：`--device=/dev/xxx`，别开特权。
- 根文件系统尽量只读：`--read-only`，再用 `--tmpfs` 给必须可写的目录。
- 别以 root 跑容器进程：Dockerfile 里 `USER`，或 `--user 10001`。
- 保留默认的 seccomp 和 AppArmor/SELinux，别用 `--security-opt seccomp=unconfined` 之类关掉。

**在 Kubernetes 里**：用 Pod Security Standards 的 `restricted` 级别，或准入策略（Kyverno / Gatekeeper）直接拦下 `privileged: true`、`allowPrivilegeEscalation: true` 和危险 capability。（这部分属于 Kubernetes 安全，后面会有专门的关。）

## 怎么发现

- **在容器里自查**（不靠工具判断自己处在什么样的容器里）：
  ```bash
  cat /proc/partitions           # 能看到宿主机块设备 → 很可能是特权容器
  capsh --print 2>/dev/null      # Current 里有一长串能力 → 不正常
  grep Cap /proc/self/status     # CapEff 接近 full（如 000001ffffffffff）→ 可疑
  ```
- **在宿主机/集群侧**：
  ```bash
  docker ps -q | xargs -r docker inspect \
    --format '{{.Name}} privileged={{.HostConfig.Privileged}}'
  ```
  Kubernetes 里查 `securityContext.privileged: true` 的 Pod。
- **运行时告警**：用 Falco 这类工具对「容器内执行 mount 宿主机块设备」告警（运行时检测）。

## 一句话总结

`--privileged` 不是漏洞，是配置。它把隔离的每一层都拆了，所以防御也简单：别开它，按最小权限给。
