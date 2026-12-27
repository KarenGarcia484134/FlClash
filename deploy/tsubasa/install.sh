#!/usr/bin/env bash
set -euo pipefail

REPO="${TSUBASA_REPO:-KarenGarcia484134/FlClash}"
BRANCH="${TSUBASA_BRANCH:-main}"
INSTALL_DIR="/opt/tsubasa"
BIN_PATH="${INSTALL_DIR}/tsubasa-tun"
ETC_DIR="/etc/tsubasa"
SH_DIR="${ETC_DIR}/sh"
CLI_BIN="/usr/local/bin/tsubasa"
CLI_ALIAS="/usr/local/bin/tb"

RED='\033[31m'
GREEN='\033[32m'
YELLOW='\033[33m'
CYAN='\033[36m'
RESET='\033[0m'

info()  { printf '%b[tsubasa]%b %s\n' "$CYAN" "$RESET" "$*"; }
ok()    { printf '%b[tsubasa]%b %s\n' "$GREEN" "$RESET" "$*"; }
warn()  { printf '%b[tsubasa]%b %s\n' "$YELLOW" "$RESET" "$*" >&2; }
die()   { printf '%b[tsubasa] 错误:%b %s\n' "$RED" "$RESET" "$*" >&2; exit 1; }

usage() {
  cat <<'EOF'
Usage: install.sh [options]

  --version TAG        Download tsubasa-tun from a specific GitHub Release tag (default: latest)
  --bin FILE           Install tsubasa-tun from a local binary instead of downloading
  --script FILE        Install tsubasa.sh from a local file instead of downloading
  --adopt              Non-interactive upgrade: keep existing configs/units, update binary & CLI
  --ports RANGE        Initial UDP port or range for fresh install (default: 15300-15307)
  --password PASS      Initial PSK password for fresh install (default: random)
  --mode MODE          Initial preset: obfs-plain | quic | plain | obfs-tls (default: obfs-plain)
  --sni HOST           Look-site host for quic preset (default: www.cloudflare.com)
  --no-start           Install binary and CLI without creating or starting a service
  -h, --help           Show this help
EOF
}

VERSION="latest"
LOCAL_BIN=""
LOCAL_SCRIPT=""
ADOPT=0
NO_START=0
INIT_PORTS="15300-15307"
INIT_PASSWORD=""
INIT_MODE="obfs-plain"
INIT_SNI="www.cloudflare.com"

while (($#)); do
  case "$1" in
    --version)   VERSION="${2:?--version requires a tag}"; shift 2 ;;
    --version=*) VERSION="${1#*=}"; shift ;;
    --bin)       LOCAL_BIN="${2:?--bin requires a path}"; shift 2 ;;
    --bin=*)     LOCAL_BIN="${1#*=}"; shift ;;
    --script)    LOCAL_SCRIPT="${2:?--script requires a path}"; shift 2 ;;
    --script=*)  LOCAL_SCRIPT="${1#*=}"; shift ;;
    --adopt)     ADOPT=1; shift ;;
    --no-start)  NO_START=1; shift ;;
    --ports)     INIT_PORTS="${2:?--ports requires a value}"; shift 2 ;;
    --ports=*)   INIT_PORTS="${1#*=}"; shift ;;
    --password)  INIT_PASSWORD="${2:?--password requires a value}"; shift 2 ;;
    --password=*) INIT_PASSWORD="${1#*=}"; shift ;;
    --mode)      INIT_MODE="${2:?--mode requires a value}"; shift 2 ;;
    --mode=*)    INIT_MODE="${1#*=}"; shift ;;
    --sni)       INIT_SNI="${2:?--sni requires a value}"; shift 2 ;;
    --sni=*)     INIT_SNI="${1#*=}"; shift ;;
    -h|--help)   usage; exit 0 ;;
    *)           die "未知参数: $1" ;;
  esac
done

[[ "$(id -u)" -eq 0 ]] || die "请使用 root 权限运行 (sudo bash ...)"
[[ "$(uname -s)" == "Linux" ]] || die "仅支持 Linux 服务器"

case "$(uname -m)" in
  x86_64|amd64)   ARCH="amd64" ;;
  aarch64|arm64)  ARCH="arm64" ;;
  *)              die "不支持的架构: $(uname -m)（仅支持 amd64 / arm64）" ;;
esac

command -v systemctl >/dev/null 2>&1 || die "需要 systemd 环境"

download_file() {
  local url="$1" dest="$2"
  if command -v curl >/dev/null 2>&1; then
    curl -fsSL --retry 3 --connect-timeout 15 -o "$dest" "$url"
  elif command -v wget >/dev/null 2>&1; then
    wget -qO "$dest" --tries=3 --timeout=15 "$url"
  else
    die "缺少 curl 或 wget，无法下载文件"
  fi
}

install_deps() {
  local missing=()
  command -v curl >/dev/null 2>&1 || command -v wget >/dev/null 2>&1 || missing+=(curl)
  command -v openssl >/dev/null 2>&1 || missing+=(openssl)
  command -v ss >/dev/null 2>&1 || missing+=(iproute2)
  if ((${#missing[@]} == 0)); then
    return 0
  fi
  info "安装依赖: ${missing[*]}"
  if command -v apt-get >/dev/null 2>&1; then
    apt-get update -qq && apt-get install -y -qq "${missing[@]}" >/dev/null
  elif command -v dnf >/dev/null 2>&1; then
    dnf install -y -q "${missing[@]}" >/dev/null
  elif command -v yum >/dev/null 2>&1; then
    yum install -y -q "${missing[@]}" >/dev/null
  elif command -v apk >/dev/null 2>&1; then
    apk add --no-cache "${missing[@]}" >/dev/null
  fi
}

install_binary() {
  mkdir -p "$INSTALL_DIR"
  local tmp_bin tmp_sums asset base_url expected actual
  tmp_bin="$(mktemp "${INSTALL_DIR}/.tsubasa-tun.XXXXXX")"
  tmp_sums="$(mktemp)"
  trap 'rm -f "$tmp_bin" "$tmp_sums"' RETURN

  if [[ -n "$LOCAL_BIN" ]]; then
    [[ -f "$LOCAL_BIN" ]] || die "找不到本地二进制: $LOCAL_BIN"
    cp "$LOCAL_BIN" "$tmp_bin"
  else
    asset="tsubasa-tun-linux-${ARCH}"
    if [[ "$VERSION" == "latest" ]]; then
      base_url="https://github.com/${REPO}/releases/latest/download"
    else
      base_url="https://github.com/${REPO}/releases/download/${VERSION}"
    fi
    info "下载 ${asset} (${VERSION})..."
    download_file "${base_url}/${asset}" "$tmp_bin" || die "下载 ${asset} 失败"
    if download_file "${base_url}/SHA256SUMS" "$tmp_sums" 2>/dev/null; then
      expected="$(awk -v f="$asset" '$2 == f {print $1; exit}' "$tmp_sums")"
      if [[ -n "$expected" ]]; then
        actual="$(sha256sum "$tmp_bin" | awk '{print $1}')"
        [[ "$actual" == "$expected" ]] || die "SHA256 校验失败: expected=${expected} actual=${actual}"
        ok "SHA256 校验通过"
      fi
    fi
  fi

  chmod 755 "$tmp_bin"
  "$tmp_bin" -version >/dev/null 2>&1 || die "下载/提供的 tsubasa-tun 无法在此主机执行"

  if [[ -f "$BIN_PATH" ]]; then
    cp -f "$BIN_PATH" "${BIN_PATH}.bak"
  fi
  mv -f "$tmp_bin" "$BIN_PATH"
  ln -sf "$BIN_PATH" /usr/local/bin/tsubasa-tun
  ok "核心已安装: $("$BIN_PATH" -version)"
}

install_scripts() {
  mkdir -p "$SH_DIR"
  local tmp_sh raw_base
  tmp_sh="$(mktemp "${SH_DIR}/.tsubasa.sh.XXXXXX")"
  trap 'rm -f "$tmp_sh"' RETURN
  raw_base="https://raw.githubusercontent.com/${REPO}/${BRANCH}/deploy/tsubasa"

  if [[ -n "$LOCAL_SCRIPT" ]]; then
    [[ -f "$LOCAL_SCRIPT" ]] || die "找不到本地脚本: $LOCAL_SCRIPT"
    cp "$LOCAL_SCRIPT" "$tmp_sh"
  elif [[ -f "$(dirname "${BASH_SOURCE[0]:-/dev/null}")/tsubasa.sh" ]]; then
    cp "$(dirname "${BASH_SOURCE[0]}")/tsubasa.sh" "$tmp_sh"
  else
    info "下载管理脚本 tsubasa.sh..."
    download_file "${raw_base}/tsubasa.sh" "$tmp_sh" || die "下载 tsubasa.sh 失败"
  fi

  chmod 755 "$tmp_sh"
  mv -f "$tmp_sh" "${SH_DIR}/tsubasa.sh"

  cat > "${SH_DIR}/install.sh" <<EOF
#!/usr/bin/env bash
exec bash <(curl -fsSL "https://raw.githubusercontent.com/${REPO}/${BRANCH}/deploy/tsubasa/install.sh") "\$@"
EOF
  chmod 755 "${SH_DIR}/install.sh"

  ln -sf "${SH_DIR}/tsubasa.sh" "$CLI_BIN"
  ln -sf "${SH_DIR}/tsubasa.sh" "$CLI_ALIAS"
  ok "管理命令已就绪: tsubasa / tb"
}

install_template_unit() {
  cat > /etc/systemd/system/tsubasa@.service <<'EOF'
[Unit]
Description=tsubasa relay server (%i)
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
EnvironmentFile=/etc/tsubasa/%i.env
ExecStart=/opt/tsubasa/tsubasa-tun -config /etc/tsubasa/%i.toml
ExecReload=/bin/kill -HUP $MAINPID
Restart=on-failure
RestartSec=3
KillSignal=SIGTERM
TimeoutStopSec=20
LimitNOFILE=1048576

[Install]
WantedBy=multi-user.target
EOF
  systemctl daemon-reload
}

RESTARTED_COUNT=0

restart_existing_units() {
  local unit
  RESTARTED_COUNT=0
  shopt -s nullglob
  for unit_file in /etc/systemd/system/tsubasa.service /etc/systemd/system/tsubasa-*.service; do
    unit="$(basename "$unit_file")"
    if systemctl is-active --quiet "$unit" || systemctl is-enabled --quiet "$unit" 2>/dev/null; then
      info "重启已有服务: $unit"
      systemctl restart "$unit"
      sleep 1
      systemctl is-active --quiet "$unit" || die "服务 $unit 重启后未处于 active 状态"
      RESTARTED_COUNT=$((RESTARTED_COUNT + 1))
    fi
  done
  while IFS= read -r unit; do
    [[ -n "$unit" ]] || continue
    info "重启多实例服务: $unit"
    systemctl restart "$unit"
    sleep 1
    systemctl is-active --quiet "$unit" || die "服务 $unit 重启后未处于 active 状态"
    RESTARTED_COUNT=$((RESTARTED_COUNT + 1))
  done < <(systemctl list-units --type=service --all --no-legend 'tsubasa@*.service' | awk '{print $1}')
  shopt -u nullglob
}

has_existing_deploy() {
  [[ -f /etc/systemd/system/tsubasa.service ]] && return 0
  shopt -s nullglob
  local units=(/etc/systemd/system/tsubasa-*.service)
  local tomls=("${ETC_DIR}"/*.toml)
  shopt -u nullglob
  ((${#units[@]} > 0 || ${#tomls[@]} > 0))
}

main() {
  install_deps
  install_binary
  install_scripts
  install_template_unit

  if ((NO_START)); then
    ok "安装完成（--no-start）。运行 'tsubasa' 或 'tb' 进行管理。"
    exit 0
  fi

  if has_existing_deploy; then
    info "检测到已有 tsubasa 部署，保留全部现有配置与密码..."
    restart_existing_units
    ok "已升级核心与脚本，共重启 ${RESTARTED_COUNT} 个运行中服务。"
    if ((ADOPT == 0)); then
      "$CLI_BIN" status
    fi
    exit 0
  fi

  info "首次安装，创建默认配置 (${INIT_MODE}, UDP ${INIT_PORTS})..."
  local pass_arg="${INIT_PASSWORD:-auto}"
  "$CLI_BIN" add "$INIT_MODE" "$INIT_PORTS" "$pass_arg" "server" "$INIT_SNI"
  echo
  ok "安装完成！随时运行 'tsubasa' 或 'tb' 打开管理菜单，'tb help' 查看全部命令。"
}

main
