# 第 1 关：`--privileged` —— 一次关掉好几层隔离

> 主题：Docker 错误配置 · 特权容器（`--privileged`）
> 难度：★☆☆☆☆（容器逃逸的「hello world」，最经典的一种）

## 场景

运维图省事，用 `docker run --privileged` 起了一个容器。`--privileged` 一个开关就：

- 把宿主机**所有**设备（包括硬盘 `/dev/vda` 这类块设备）暴露进容器；
- 还回了几乎**所有 Linux 能力**（capabilities）；
- 放开了设备 cgroup 和一堆内核接口的限制。

于是容器里的 root，离宿主机的 root 只差几条命令。

## 你的目标

宿主机上藏了一个 flag，普通容器里是**读不到**的（它没被挂进容器）。
请从容器内部逃到宿主机，把它读出来。

## 启动

```bash
bash setup.sh
```

脚本会起一个名为 `escape-lab-01` 的 `--privileged` 容器，并在宿主机上放好 flag。

进入容器：

```bash
docker exec -it escape-lab-01 bash      # 按你机器的情况，可能要加 sudo
```

## 通关检查

在容器里拿到 flag 后，回到宿主机运行：

```bash
bash check.sh 'FLAG{...把你抓到的粘进来...}'
```

对了就算过关。

## 提示与讲解

- 卡住了，一级一级看 [`hints.md`](hints.md)。
- 想看完整原理和步骤，看 [`walkthrough.md`](walkthrough.md)。
- **真正重要的部分**——怎么防住它、怎么发现它——在 [`defense.md`](defense.md)。闯关是手段，会防御才是目的。

## 清理

```bash
bash cleanup.sh
```

## ⚠️ 安全须知

这一关起的容器基本等于把宿主机 root 交了出去。**只在你自己的隔离实验机**（完整虚拟机，或 Mac 上 OrbStack 的一台专用机器）里做。别在放着真实数据的机器上跑，做完记得 `cleanup.sh`。
