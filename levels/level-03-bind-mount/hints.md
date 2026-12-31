# 第 3 关 · 分级提示

<details>
<summary>提示 1 —— 看看容器里多了什么</summary>

这个容器启动时挂了 `-v /:/host`。进去看看：

```bash
ls /host
```

`/host` 下面是什么？和你平时在容器里看到的 `/` 比一比。
</details>

<details>
<summary>提示 2 —— /host 就是宿主机</summary>

`/host` 就是宿主机的整个根文件系统，直接可读可写。宿主机上的任何文件都在它下面，按原来的路径找：

```bash
ls /host/opt/escape-lab/flags/
cat /host/opt/escape-lab/flags/03
```

真实攻击里，这时还能读 `/host/etc/shadow`（宿主账号哈希）、`/host/root/.ssh/`（SSH 私钥），或往 `/host/root/.ssh/authorized_keys` 写个公钥留后门——即使挂的是只读（`:ro`），读走这些也已经够了。
</details>
