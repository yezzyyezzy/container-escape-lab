# 第 3 关：危险的绑定挂载 —— `-v /:/host`

> 主题：Docker 错误配置 · 危险的 bind mount
> 难度：★☆☆☆☆（不需要任何特权或能力，只是一个启动参数写错）
> 建议先过第 1 关。

## 场景

`docker run -v 宿主路径:容器路径` 会把宿主机的目录**原样**挂进容器，不经过任何隔离。常见的误用：

- `-v /:/host`：把整个宿主机根目录挂进来，最极端；
- `-v /etc:/etc-host`、`-v /root:/root`、`-v /var/run:/var/run`：挂敏感目录。

这一关的容器**没有 `--privileged`、没加任何能力**，只是启动时写了 `-v /:/host`。就这一个参数，容器已经能读写整台宿主机了。

## 你的目标

宿主机上有一个 flag（没有单独挂进来）。从这个无特权容器里把它读出来。

## 启动

```bash
bash setup.sh
docker exec -it escape-lab-03 bash      # 可能要加 sudo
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
