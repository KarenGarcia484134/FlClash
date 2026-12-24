# tsubasa 一键部署与管理脚本

参考 233boy 交互习惯编写的 `tsubasa-tun` 服务端一键安装与管理脚本（命令别名 `tsubasa` / `tb`），直接对接本仓库发布页的优化版 Linux `amd64` / `arm64` 静态二进制与 FlClash/Concord `tsubasa://` 分享链接。

## 一键安装 / 原地升级

```bash
bash <(wget -qO- https://raw.githubusercontent.com/KarenGarcia484134/FlClash/main/deploy/tsubasa/install.sh)
```

或使用 `curl`：

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/KarenGarcia484134/FlClash/main/deploy/tsubasa/install.sh)
```

- **首次安装**：自动下载对应架构（`amd64` / `arm64`）并校验 `SHA256SUMS`，创建默认 `obfs-tls` + `FEC` + `15300-15307` 多端口配置，生成随机密码、配置 systemd 并输出 `tsubasa://` 链接与 FlClash YAML。
- **已有节点升级**（`--adopt`）：自动保留 `/etc/tsubasa/*.toml`、密码 `.env` 与现有 systemd 服务，仅原子升级 `/opt/tsubasa/tsubasa-tun`、安装 `tsubasa`/`tb` 命令并重启服务。
- **⚠️ 跨代协议升级注意**：`v310.x` 起使用线协议 v2，与 `v301.x` 及更早版本（线协议 v1）**不互通**；从 `v301.x` 升级时，需将服务端、链路中继与 FlClash/Concord 客户端同步升级至 `v310.x`。

## 常用命令

```bash
tb                  # 打开交互式管理菜单
tb info             # 查看配置详情、tsubasa:// 分享链接与 FlClash YAML
tb url              # 仅输出 tsubasa:// 链接
tb qr               # 终端二维码
tb clash            # 仅输出 FlClash YAML 节点配置
tb add              # 新增配置（支持多实例 obfs-tls / obfs-plain / quic / plain）
tb port             # 快捷修改监听端口或端口范围
tb passwd           # 快捷修改连接密码
tb obfs             # 快捷切换 tls / plain / none
tb bbr              # 开启 BBR 与 16MB UDP 缓冲区调优
tb update           # 从 GitHub Release 更新核心与脚本
tb status / tb log  # 查看状态、监听端口与实时日志
```
