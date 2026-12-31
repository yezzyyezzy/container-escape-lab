# 第 2 关：挂载 `docker.sock` —— 把宿主机的钥匙放进容器

> 主题：Docker 错误配置 · 挂载 docker.sock
> 难度：★★☆☆☆
> 建议先过第 1 关，并了解「`docker` 组等于 root」。

## 场景

很常见的一种做法：容器里想「管理其它容器」（CI、构建、监控面板等），于是把宿主机的
`/var/run/docker.sock` 挂了进来。

但 docker.sock 是 Docker 守护进程的控制接口，而**守护进程是以 root 跑的**。能跟它说话，就能让它替你起任意容器——包括一个挂着宿主机整个文件系统的特权容器。所以：

> 把 docker.sock 挂进容器 ≈ 把宿主机 root 交给容器。

这一关的容器**本身不是特权容器**，第 1 关那套「挂 `/dev/vda`」在这里行不通——你得换思路。

## 你的目标

从这个普通容器出发，读到宿主机上的 flag（同样没挂进容器）。

## 启动

```bash
bash setup.sh
docker exec -it escape-lab-02 sh      # 可能要加 sudo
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
