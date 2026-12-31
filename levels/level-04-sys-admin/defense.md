# 第 4 关 · 防御与检测

## 怎么防

**核心：按最小权限给能力，永远不要随手加 `CAP_SYS_ADMIN`，也不要用 `--privileged`。**

- `--cap-drop=ALL` 起步，只按需 `--cap-add` 真正需要的单个能力。`SYS_ADMIN` 几乎等于 root，绝大多数业务不需要它。
- 保留默认的 seccomp 和 AppArmor/SELinux，别用 `seccomp=unconfined` 之类关掉——多一层会增加逃逸难度。
- 用更安全的默认：**cgroup v2**（没有 `release_agent` 这套机制）、userns-remap、rootless Docker / Podman。
- 容器进程别用 root 跑。

**在 Kubernetes 里**：用 Pod Security Standards 的 `restricted`，或 Kyverno / Gatekeeper，直接拦下 `securityContext.capabilities.add` 里出现 `SYS_ADMIN`、以及 `privileged: true` 的 Pod。

## 怎么发现

- **容器内自查**：

  ```bash
  grep CapEff /proc/self/status     # 和默认容器比，多出来的位就是额外能力
  capsh --decode=$(grep CapEff /proc/self/status | awk '{print $2}')   # 解码成能力名
  ```

  出现 `cap_sys_admin` 就要警惕。

- **宿主机/集群侧**：

  ```bash
  docker ps -q | xargs -r docker inspect \
    --format '{{.Name}} caps={{.HostConfig.CapAdd}} priv={{.HostConfig.Privileged}}'
  ```

  查哪些容器加了 `SYS_ADMIN` 或开了特权；Kubernetes 里查 `capabilities.add` 和 `privileged`。

- **运行时告警**：Falco 等可对「容器内挂载 cgroup 文件系统」「写 `release_agent` / `notify_on_release`」这类高度可疑的行为告警——正常业务几乎不会这么做。

## 一句话总结

`CAP_SYS_ADMIN` 几乎等于 root，一个就够逃逸。防御：最小能力、别加 `SYS_ADMIN`、别用 `--privileged`、换 cgroup v2。
