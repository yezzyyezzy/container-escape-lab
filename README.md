# container-escape-lab · 容器逃逸教学实验

一个**可复现、可自清理**的容器安全教学 lab，演示几类**配置不当**导致的「容器逃逸」——即容器内的进程突破隔离、拿到承载它的宿主机的控制权。所有场景都在一台**独立实验虚拟机本机范围内**演示，逃到宿主为止。

> 这是「容器安全 lab」项目的延续。上一阶段在 `container-security-lab` 做的是 runC 隔离机制实验；本仓库聚焦**误配置导致的逃逸**，与之互补。

---

## ⚠️ 安全与合规声明（务必先读）

- 本仓库**仅用于授权环境下的安全学习与防御研究**。请只在**你自己拥有、可随意销毁的实验虚拟机**上运行，且该机器有 root、与生产/他人环境完全隔离。
- 所有演示的终点都是**承载容器的那台宿主机本身**。**严禁**用这些技术去攻击或探测云平台底座、其它租户、宿主之外的任何系统或网络——那既超出本 lab 范围，也可能违法。
- 脚本会在实验机宿主上创建标记/证据文件（如 `/root/host_proof.txt`）以证明逃逸成功，并提供 `cleanup.sh` 一键清除。
- 这些"攻击"手法本质是**运维配置错误**。了解它们的目的，是为了在真实环境中**避免并检测**这些配置。每个场景都附带「如何防御」。

---

## 实验环境

本 lab 在如下云端实验虚拟机上编写并实跑验证（文档中的输出均为真实结果，非编造）：

| 项目 | 值 |
| --- | --- |
| 内核 | 6.18（Firecracker microVM） |
| Docker | 29.10.2 (Community) |
| runC | 1.5.3 |
| Cgroup | **v1**（场景 1B/3B 的 release_agent 依赖 v1） |
| 宿主根 | `/dev/vda`，ext4 |
| 镜像 | `alpine:latest`（~13MB）、`docker:cli`（~225MB，仅场景2用） |

> 换一台机器时，宿主根设备/文件系统类型可能不同，脚本已自动探测（见 `scripts/lib.sh`）。cgroup v2 的机器上，依赖 `release_agent` 的 1B/3B 不适用（这本身就是 v2 更安全的体现）。

---

## 快速开始

```bash
# 0) 克隆到你的实验虚拟机（有 root、可销毁）
git clone https://github.com/yezzyyezzy/container-escape-lab.git
cd container-escape-lab

# 1) 一键准备：启动 dockerd + 拉取小镜像
sudo ./scripts/setup.sh

# 2) 逐个运行场景（每个脚本会自己验证并打印宿主侧证据）
sudo ./scenarios/01-privileged/run.sh
sudo ./scenarios/02-docker-sock/run.sh
sudo ./scenarios/03-caps-and-mounts/run.sh

# 3) 一键清理（容器 + 宿主证据文件）
sudo ./scripts/cleanup.sh
# 连镜像一起删、释放磁盘：
sudo ./scripts/cleanup.sh --images
```

---

## 场景一览

| # | 场景 | 误配置 | 需要特权? | 逃逸效果 | 说明 |
| --- | --- | --- | --- | --- | --- |
| 1 | [`--privileged` 特权容器](scenarios/01-privileged/) | `--privileged` | 是 | 挂宿主磁盘读写宿主 / release_agent 在宿主执行命令 | 最经典入口 |
| 2 | [挂载宿主 `docker.sock`](scenarios/02-docker-sock/) | `-v /var/run/docker.sock` | **否** | 指挥宿主 daemon 新建容器，完全控制宿主 | 无需任何特权 |
| 3 | [危险绑定挂载 / 多余能力](scenarios/03-caps-and-mounts/) | `-v /:/host` / `--cap-add=SYS_ADMIN` | 否 / 单个能力 | 直接读写宿主 / 仅一个 cap 即逃逸 | 两类高频误配 |

每个场景目录里都有一份 `README.md`，按「**原理说明 → 触发命令 → 观察到的逃逸效果（真实输出）→ 为什么会这样 → 如何防御**」组织；配套 `run.sh` 可一键跑通并自带宿主侧验证。

---

## 仓库结构

```
container-escape-lab/
├── README.md                          # 本文件：总览 + 安全声明
├── scripts/
│   ├── lib.sh                         # 公共函数（环境探测/镜像准备/标记文件等）
│   ├── setup.sh                       # 一键：启动 dockerd + 拉镜像
│   └── cleanup.sh                     # 一键：清容器/证据文件（--images 连镜像一起删）
└── scenarios/
    ├── 01-privileged/     { README.md, run.sh }
    ├── 02-docker-sock/    { README.md, run.sh }
    └── 03-caps-and-mounts/{ README.md, run.sh }
```

---

## 防御总览（跨场景通用）

1. **最小权限**：`--cap-drop=ALL` 起步，按需最小 `--cap-add`；永不用 `--privileged`，永不随手加 `CAP_SYS_ADMIN`。
2. **不暴露 docker.sock**：构建镜像用 rootless 工具（Kaniko/Buildah/BuildKit）；远程管理走 mTLS 或 socket 代理白名单。
3. **谨慎挂载**：绝不 `-v /`、`-v /etc`、`-v /root`、`-v /var/run`；只挂必要子目录。
4. **保留默认防线**：seccomp、AppArmor/SELinux 保持开启，别 `seccomp=unconfined`。
5. **用更安全的默认**：cgroup v2、userns-remap、rootless Docker / Podman。
6. **编排层兜底**：Kubernetes Pod Security Standards（restricted）、OPA/Gatekeeper、Kyverno 拦截危险 Pod。
7. **运行时检测**：Falco 等对容器内 `mount`、写 `release_agent`、访问宿主设备/socket 告警。

---

## 磁盘占用

本 lab 刻意只用小镜像（`alpine` ~13MB、`docker:cli` ~225MB），实验用容器全部 `--rm` 自动销毁。跑完 `sudo ./scripts/cleanup.sh --images` 即可回收全部空间。
