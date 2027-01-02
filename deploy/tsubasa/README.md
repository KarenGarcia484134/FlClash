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

- **首次安装**：自动下载对应架构（`amd64` / `arm64`）并校验 `SHA256SUMS`，创建默认 `obfs-plain`（无 TLS 前缀混淆）+ `FEC` + `15300-15307` 多端口配置，生成随机密码、配置 systemd 并输出 `tsubasa://` 链接与 FlClash YAML。
- **已有节点升级**（`--adopt`）：自动保留 `/etc/tsubasa/*.toml`、密码 `.env` 与现有 systemd 服务，仅原子升级 `/opt/tsubasa/tsubasa-tun`、安装 `tsubasa`/`tb` 命令并重启服务。
- **⚠️ 协议版本说明**：`v310.x` / `v312.x` / `v313.x` / `v314.x` 使用线协议 v2，同代之间互通（`v314.72+` 新增 Server Knock 抗断流、单连接限速路径轮换、单端口 QUIC 断线修复、TLS 握手分片重组、Linux 单核并发调度与小带宽页面响应优化；`v314.03` 包含服务端 DoS/SSRF 修复与流续期），但与 `v301.x` 及更早版本（线协议 v1）**不互通**。`v313.05+` 不建议在 UDP 模式下配置 `obfs-prefix = "tls"`，`look=quic` 可留空 `sni` 由客户端自动选择内置 Akamai 站点，如需手动指定请避免 `www.google.com` / `www.youtube.com` / `www.facebook.com`。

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
