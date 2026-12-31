# 第 3 关 · 防御与检测

## 怎么防

**只挂真正需要的子目录，绝不挂宿主机的敏感路径。**

- 永远不要 `-v /`、`-v /etc`、`-v /root`、`-v /var/run`、`-v /home`。只挂业务真正要用的那一个子目录。
- 需要给容器一点数据，优先用命名卷（named volume）或专门的数据目录，而不是把宿主机路径直接映射进去。
- 挂进去的目录尽量只读（`:ro`），但记住：只读挡不住**读取**敏感文件，所以关键是别挂敏感路径，而不是加个 `:ro` 就安心。
- 容器进程别用 root 跑（`USER` / `--user`），降低写入宿主机文件的影响。

**在 Kubernetes 里**：用准入策略（Pod Security Standards 的 `restricted`、Kyverno、Gatekeeper）禁止危险的 `hostPath`，尤其是挂 `/`、`/etc`、`/var/run/docker.sock`、`/proc` 这些。

## 怎么发现

- **容器内自查**：看看有没有可疑的宿主机目录被挂进来。

  ```bash
  cat /proc/self/mountinfo | grep -vE 'overlay|proc|sysfs|tmpfs|cgroup|mqueue|devpts'
  ```

  出现宿主机的真实路径（尤其是 `/`、`/etc`、`/root`）就要警惕。

- **宿主机/集群侧**：

  ```bash
  docker ps -q | xargs -r docker inspect \
    --format '{{.Name}}: {{range .Mounts}}{{.Source}}->{{.Destination}} {{end}}'
  ```

  查有没有把宿主机敏感路径挂进容器的；Kubernetes 里查 `hostPath` 卷。

- **运行时告警**：Falco 等可对「容器读写宿主机敏感文件（如 `/etc/shadow`、`/root/.ssh`）」告警。

## 一句话总结

bind mount 不需要任何特权就能给容器宿主机的文件。防御很简单：只挂必要子目录，永远别挂宿主机根和敏感目录。
