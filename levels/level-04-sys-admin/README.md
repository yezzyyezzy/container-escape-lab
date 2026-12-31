# 第 4 关：一个多余的能力 —— `CAP_SYS_ADMIN`

> 主题：容器逃逸与攻击面 · 危险能力 + cgroup v1 `release_agent`
> 难度：★★★☆☆
> 建议先过第 1 关，并了解 capabilities 和 cgroups 是什么。

## 场景

有人觉得容器「跑不起来、少点权限」，随手加了 `--cap-add=SYS_ADMIN`。这个容器**不是特权容器**，seccomp 也还开着——但只多这一个能力，就足以逃到宿主机。

原理用的是 cgroup v1 的 `release_agent`：当一个 cgroup 里最后一个进程退出、且开了 `notify_on_release` 时，内核会**以宿主机 root 的身份**执行 `release_agent` 指定的那个程序。而挂载 cgroup、写这些文件，正好需要 `CAP_SYS_ADMIN`。于是：有了 `SYS_ADMIN`，就能让内核替你在宿主机上跑任意命令。

> 这一关依赖 **cgroup v1**。在 cgroup v2 的机器上这条路走不通——这本身就是 v2 更安全的体现。也正因此，`--privileged` 容器（天然包含 `SYS_ADMIN`）同样能这么逃。

## 你的目标

宿主机上有一个 flag（没有挂进容器）。只靠这一个 `SYS_ADMIN` 能力，在宿主机上执行命令，把 flag 弄出来。

## 启动

```bash
bash setup.sh
docker exec -it escape-lab-04 bash      # 可能要加 sudo
```

## 通关检查

```bash
bash check.sh 'FLAG{...}'
```

## 提示与讲解

- [`hints.md`](hints.md) · [`walkthrough.md`](walkthrough.md) · [`defense.md`](defense.md)

## 清理

```bash
bash cleanup.sh
```

## ⚠️ 安全须知

只在你自己的隔离实验机里做，做完 `cleanup.sh`。
