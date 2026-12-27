#!/usr/bin/env bash
set -euo pipefail

SH_VER="v1.2"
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
BLUE='\033[34m'
MAGENTA='\033[35m'
CYAN='\033[36m'
GRAY='\033[90m'
RESET='\033[0m'

_red()     { printf '%b%s%b' "$RED" "$*" "$RESET"; }
_green()   { printf '%b%s%b' "$GREEN" "$*" "$RESET"; }
_yellow()  { printf '%b%s%b' "$YELLOW" "$*" "$RESET"; }
_cyan()    { printf '%b%s%b' "$CYAN" "$*" "$RESET"; }
_magenta() { printf '%b%s%b' "$MAGENTA" "$*" "$RESET"; }
_gray()    { printf '%b%s%b' "$GRAY" "$*" "$RESET"; }

msg()  { printf '%b\n' "$*"; }
warn() { printf '%b[警告]%b %s\n' "$YELLOW" "$RESET" "$*" >&2; }
err()  { printf '%b[错误]%b %s\n' "$RED" "$RESET" "$*" >&2; exit 1; }

require_root() {
  [[ "$(id -u)" -eq 0 ]] || err "请使用 root 权限执行（例如 sudo tb ...）"
}

detect_arch() {
  case "$(uname -m)" in
    x86_64|amd64)  echo "amd64" ;;
    aarch64|arm64) echo "arm64" ;;
    *) err "不支持的 CPU 架构: $(uname -m)" ;;
  esac
}

download_file() {
  local url="$1" dest="$2"
  if command -v curl >/dev/null 2>&1; then
    curl -fsSL --retry 3 --connect-timeout 15 -o "$dest" "$url"
  elif command -v wget >/dev/null 2>&1; then
    wget -qO "$dest" --tries=3 --timeout=15 "$url"
  else
    err "缺少 curl 或 wget"
  fi
}

get_public_ip() {
  local ip=""
  for url in "https://api4.ipify.org" "https://ipv4.icanhazip.com" "https://ifconfig.me/ip"; do
    ip="$(curl -fsS -4 --max-time 4 "$url" 2>/dev/null | tr -d '[:space:]' || true)"
    if [[ "$ip" =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
      echo "$ip"
      return 0
    fi
  done
  for url in "https://api6.ipify.org" "https://ipv6.icanhazip.com"; do
    ip="$(curl -fsS -6 --max-time 4 "$url" 2>/dev/null | tr -d '[:space:]' || true)"
    if [[ "$ip" == *:* ]]; then
      echo "$ip"
      return 0
    fi
  done
  ip="$(hostname -I 2>/dev/null | awk '{print $1}' || true)"
  echo "${ip:-127.0.0.1}"
}

gen_password() {
  if command -v openssl >/dev/null 2>&1; then
    openssl rand -base64 24 | tr -dc 'A-Za-z0-9' | head -c 24
  else
    tr -dc 'A-Za-z0-9' </dev/urandom | head -c 24
  fi
  echo
}

url_encode() {
  local s="$1" i c out=""
  for ((i = 0; i < ${#s}; i++)); do
    c="${s:i:1}"
    case "$c" in
      [a-zA-Z0-9.~_-]) out+="$c" ;;
      *) printf -v c '%%%02X' "'$c"; out+="$c" ;;
    esac
  done
  printf '%s' "$out"
}

port_in_use() {
  local p="$1"
  ss -H -lun "sport = :${p}" 2>/dev/null | grep -q .
}

get_free_port_range() {
  local span="${1:-8}" try start ok p
  for ((try = 0; try < 40; try++)); do
    start=$(( (RANDOM % 40000) + 15000 ))
    ok=1
    for ((p = start; p < start + span; p++)); do
      if port_in_use "$p"; then
        ok=0
        break
      fi
    done
    if ((ok)); then
      if ((span <= 1)); then
        echo "$start"
      else
        echo "${start}-$((start + span - 1))"
      fi
      return 0
    fi
  done
  echo "15300-15307"
}

open_firewall() {
  local ports="$1"
  local spec="${ports#:}"
  local ufw_spec="${spec//-/:}"
  if command -v ufw >/dev/null 2>&1 && ufw status 2>/dev/null | grep -q "Status: active"; then
    ufw allow "${ufw_spec}/udp" >/dev/null 2>&1 || true
  elif command -v firewall-cmd >/dev/null 2>&1 && systemctl is-active --quiet firewalld 2>/dev/null; then
    firewall-cmd --permanent --add-port="${spec}/udp" >/dev/null 2>&1 || true
    firewall-cmd --reload >/dev/null 2>&1 || true
  fi
}

toml_get() {
  local file="$1" key="$2"
  awk -v k="$key" '
    /^[[:space:]]*#/ { next }
    {
      line = $0
      sub(/[[:space:]]+#.*/, "", line)
      if (match(line, "^[[:space:]]*" k "[[:space:]]*=[[:space:]]*")) {
        val = substr(line, RLENGTH + 1)
        gsub(/^[[:space:]]+|[[:space:]]+$/, "", val)
        gsub(/^"|"$/, "", val)
        print val
        exit
      }
    }
  ' "$file"
}

toml_set() {
  local file="$1" key="$2" raw_val="$3"
  local tmp
  tmp="$(mktemp)"
  awk -v k="$key" -v v="$raw_val" '
    BEGIN { done = 0 }
    {
      if (!done && $0 ~ "^[[:space:]]*" k "[[:space:]]*=") {
        print k " = " v
        done = 1
      } else {
        print
      }
    }
    END {
      if (!done) print k " = " v
    }
  ' "$file" > "$tmp"
  mv -f "$tmp" "$file"
}

toml_del() {
  local file="$1" key="$2"
  local tmp
  tmp="$(mktemp)"
  awk -v k="$key" '$0 !~ "^[[:space:]]*" k "[[:space:]]*=" { print }' "$file" > "$tmp"
  mv -f "$tmp" "$file"
}

env_get_password() {
  local env_file="$1" toml_file="$2" pw=""
  if [[ -n "$env_file" && -f "$env_file" ]]; then
    pw="$(awk -F= '/^TSUBASA_PASSWORD=/{sub(/^TSUBASA_PASSWORD=/,""); print; exit}' "$env_file" | tr -d '\r')"
    pw="${pw%\"}"; pw="${pw#\"}"
    pw="${pw%\'}"; pw="${pw#\'}"
  fi
  if [[ -z "$pw" && -n "$toml_file" && -f "$toml_file" ]]; then
    pw="$(toml_get "$toml_file" "password")"
  fi
  printf '%s' "$pw"
}

# Enumerate installed instances as: name|unit|toml|env
list_instances() {
  shopt -s nullglob
  local seen=()
  local ufile unit name toml envf inst

  for ufile in /etc/systemd/system/tsubasa.service /etc/systemd/system/tsubasa-*.service; do
    [[ -f "$ufile" ]] || continue
    unit="$(basename "$ufile")"
    toml="$(sed -n 's/.*-config[[:space:]]\+\([^[:space:]]\+\).*/\1/p' "$ufile" | head -n1)"
    envf="$(sed -n 's/^EnvironmentFile=-\{0,1\}\(.*\)$/\1/p' "$ufile" | head -n1)"
    if [[ "$unit" == "tsubasa.service" ]]; then
      name="server"
    else
      name="${unit#tsubasa-}"
      name="${name%.service}"
    fi
    [[ -n "$toml" ]] || toml="${ETC_DIR}/${name}.toml"
    [[ -n "$envf" ]] || envf="${ETC_DIR}/${name}.env"
    printf '%s|%s|%s|%s\n' "$name" "$unit" "$toml" "$envf"
    seen+=("$name")
  done

  while IFS= read -r unit; do
    [[ -n "$unit" ]] || continue
    inst="${unit#tsubasa@}"
    inst="${inst%.service}"
    toml="${ETC_DIR}/${inst}.toml"
    envf="${ETC_DIR}/${inst}.env"
    [[ -f "$toml" ]] || continue
    printf '%s|%s|%s|%s\n' "$inst" "$unit" "$toml" "$envf"
    seen+=("$inst")
  done < <({
    systemctl list-unit-files --type=service --no-legend 'tsubasa@*.service' 2>/dev/null | awk '{print $1}'
    systemctl list-units --type=service --all --no-legend 'tsubasa@*.service' 2>/dev/null | awk '{print $1}'
  } | sort -u)

  for toml in "${ETC_DIR}"/*.toml; do
    [[ -f "$toml" ]] || continue
    name="$(basename "$toml" .toml)"
    local skip=0 s
    for s in "${seen[@]:-}"; do
      [[ "$s" == "$name" ]] && skip=1 && break
    done
    # Also skip if already referenced by any unit above
    if ((skip == 0)); then
      if grep -q -- "-config[[:space:]]\+${toml}" /etc/systemd/system/tsubasa*.service 2>/dev/null; then
        continue
      fi
      envf="${ETC_DIR}/${name}.env"
      [[ -f "$envf" ]] || envf="${ETC_DIR}/tsubasa.env"
      printf '%s|%s|%s|%s\n' "$name" "tsubasa@${name}.service" "$toml" "$envf"
    fi
  done | sort -u
  shopt -u nullglob
}

resolve_instance() {
  local want="${1:-}"
  local lines=() line
  while IFS= read -r line; do
    [[ -n "$line" ]] && lines+=("$line")
  done < <(list_instances)

  ((${#lines[@]} > 0)) || err "尚未找到任何 tsubasa 配置，请先运行: tb add"

  if [[ -n "$want" ]]; then
    for line in "${lines[@]}"; do
      IFS='|' read -r name unit toml envf <<<"$line"
      if [[ "$name" == "$want" || "$unit" == "$want" || "$unit" == "${want}.service" ]]; then
        printf '%s\n' "$line"
        return 0
      fi
    done
    err "未找到名为 '${want}' 的配置（运行 'tb ls' 查看全部）"
  fi

  if ((${#lines[@]} == 1)); then
    printf '%s\n' "${lines[0]}"
    return 0
  fi

  if [[ -t 0 ]]; then
    msg "$(_cyan '请选择要操作的配置:')"
    local idx=1
    for line in "${lines[@]}"; do
      IFS='|' read -r name unit toml envf <<<"$line"
      local st listen
      st="$(systemctl is-active "$unit" 2>/dev/null || true)"; st="${st:-inactive}"
      listen="$(toml_get "$toml" listen 2>/dev/null || true)"
      printf '  %d. %-14s %-16s (%s)\n' "$idx" "$name" "${listen:-?}" "$st"
      idx=$((idx + 1))
    done
    local pick
    read -r -p "输入序号 [1-${#lines[@]}] (默认 1): " pick
    pick="${pick:-1}"
    [[ "$pick" =~ ^[0-9]+$ ]] && ((pick >= 1 && pick <= ${#lines[@]})) || err "无效序号"
    printf '%s\n' "${lines[$((pick - 1))]}"
  else
    printf '%s\n' "${lines[0]}"
  fi
}

parse_listen() {
  local listen="$1"
  local spec="${listen##*:}"
  local first="${spec%%-*}"
  local range=""
  [[ "$spec" == *-* ]] && range="$spec"
  printf '%s|%s\n' "$first" "$range"
}

supports_hello_browser() {
  local ver=""
  [[ -x "$BIN_PATH" ]] && ver="$("$BIN_PATH" -version 2>/dev/null | awk '{print $2}' || true)"
  [[ "$ver" =~ ^31[3-9]|^3[2-9][0-9]|^[4-9][0-9]{2}|^1\.31[3-9] ]]
}

build_share_url() {
  local name="$1" toml="$2" envf="$3" host="$4"
  local listen port range pw enc_pw obfs obfs_prefix fec look look_site sni
  listen="$(toml_get "$toml" listen)"
  IFS='|' read -r port range <<<"$(parse_listen "$listen")"
  pw="$(env_get_password "$envf" "$toml")"
  enc_pw="$(url_encode "$pw")"
  obfs="$(toml_get "$toml" obfs)"
  obfs_prefix="$(toml_get "$toml" obfs-prefix)"
  fec="$(toml_get "$toml" fec)"
  look="$(toml_get "$toml" look)"
  look_site="$(toml_get "$toml" look-site)"

  local host_fmt="$host"
  [[ "$host" == *:* && "$host" != \[*\] ]] && host_fmt="[${host}]"

  local params=()
  if [[ "$look" == "quic" ]]; then
    params+=("look=quic")
    supports_hello_browser && params+=("hello=browser")
    sni="${look_site%%:*}"
    [[ -n "$sni" ]] && params+=("sni=${sni}")
  elif [[ "$obfs" == "true" ]]; then
    if [[ "$obfs_prefix" == "tls" ]]; then
      params+=("obfs=tls")
    else
      params+=("obfs=plain")
    fi
  fi
  [[ "$fec" == "true" ]] && params+=("fec=true")
  if [[ -n "$range" ]]; then
    params+=("ports=${range}" "paths=4")
  elif [[ "$(toml_get "$toml" multi)" == "true" ]]; then
    params+=("paths=4")
  fi

  local query=""
  if ((${#params[@]} > 0)); then
    local IFS='&'
    query="?${params[*]}"
  fi
  local remark
  remark="$(url_encode "$(hostname -s 2>/dev/null || echo tsubasa)-${name}")"
  printf 'tsubasa://%s@%s:%s%s#%s\n' "$enc_pw" "$host_fmt" "$port" "$query" "$remark"
}

print_clash_yaml() {
  local name="$1" toml="$2" envf="$3" host="$4"
  local listen port range pw obfs obfs_prefix fec look look_site sni remark
  listen="$(toml_get "$toml" listen)"
  IFS='|' read -r port range <<<"$(parse_listen "$listen")"
  pw="$(env_get_password "$envf" "$toml")"
  obfs="$(toml_get "$toml" obfs)"
  obfs_prefix="$(toml_get "$toml" obfs-prefix)"
  fec="$(toml_get "$toml" fec)"
  look="$(toml_get "$toml" look)"
  look_site="$(toml_get "$toml" look-site)"
  remark="$(hostname -s 2>/dev/null || echo tsubasa)-${name}"

  cat <<EOF
- name: "${remark}"
  type: tsubasa
  server: ${host}
  port: ${port}
EOF
  [[ -n "$range" ]] && echo "  ports: \"${range}\""
  echo "  password: \"${pw}\""
  if [[ "$look" == "quic" ]]; then
    echo "  look: quic"
    supports_hello_browser && echo "  hello: browser"
    sni="${look_site%%:*}"
    [[ -n "$sni" ]] && echo "  sni: ${sni}"
  elif [[ "$obfs" == "true" ]]; then
    echo "  obfs: true"
    echo "  obfs-prefix: ${obfs_prefix:-none}"
  fi
  [[ "$fec" == "true" ]] && echo "  fec: true"
  if [[ -n "$range" || "$(toml_get "$toml" multi)" == "true" ]]; then
    echo "  paths: 4"
  fi
  echo "  streams-tcp: true"
  echo "  streams-udp: true"
}

cmd_list() {
  msg "$(_cyan '已安装的 tsubasa 配置列表:')"
  printf '  %-14s %-22s %-15s %-12s %s\n' "名称" "服务单元" "监听端口" "模式" "状态"
  printf '  %-14s %-22s %-15s %-12s %s\n' "--------------" "----------------------" "---------------" "------------" "--------"
  local found=0 line
  while IFS= read -r line; do
    [[ -n "$line" ]] || continue
    found=1
    IFS='|' read -r name unit toml envf <<<"$line"
    local st listen mode look obfs pref st_fmt
    st="$(systemctl is-active "$unit" 2>/dev/null || true)"; st="${st:-inactive}"
    listen="$(toml_get "$toml" listen 2>/dev/null || echo '?')"
    look="$(toml_get "$toml" look 2>/dev/null || true)"
    obfs="$(toml_get "$toml" obfs 2>/dev/null || true)"
    pref="$(toml_get "$toml" obfs-prefix 2>/dev/null || true)"
    if [[ "$look" == "quic" ]]; then
      mode="quic"
    elif [[ "$obfs" == "true" ]]; then
      mode="obfs-${pref:-plain}"
    else
      mode="plain"
    fi
    if [[ "$st" == "active" ]]; then
      st_fmt="$(_green running)"
    else
      st_fmt="$(_red "$st")"
    fi
    printf '  %-14s %-22s %-15s %-12s %b\n' "$name" "$unit" "$listen" "$mode" "$st_fmt"
  done < <(list_instances)
  ((found)) || msg "  (暂无配置，运行 'tb add' 新增)"
}

cmd_info() {
  local rec
  rec="$(resolve_instance "${1:-}")"
  IFS='|' read -r name unit toml envf <<<"$rec"
  local host listen port range pw obfs pref fec look look_site tun_addr max_rate st url
  host="$(get_public_ip)"
  listen="$(toml_get "$toml" listen)"
  IFS='|' read -r port range <<<"$(parse_listen "$listen")"
  pw="$(env_get_password "$envf" "$toml")"
  obfs="$(toml_get "$toml" obfs)"
  pref="$(toml_get "$toml" obfs-prefix)"
  fec="$(toml_get "$toml" fec)"
  look="$(toml_get "$toml" look)"
  look_site="$(toml_get "$toml" look-site)"
  tun_addr="$(toml_get "$toml" tun-addr)"
  max_rate="$(toml_get "$toml" max-rate)"
  st="$(systemctl is-active "$unit" 2>/dev/null || true)"; st="${st:-inactive}"
  url="$(build_share_url "$name" "$toml" "$envf" "$host")"

  echo
  msg "============= $(_cyan "tsubasa 配置信息 [${name}]") ============="
  printf '  %-14s : %s\n' "服务单元" "${unit} (${st})"
  printf '  %-14s : %s\n' "配置文件" "$toml"
  printf '  %-14s : %s\n' "服务器地址" "$host"
  printf '  %-14s : %s\n' "监听端口" "${listen}"
  printf '  %-14s : %s\n' "连接密码" "$pw"
  if [[ "$look" == "quic" ]]; then
    printf '  %-14s : %s\n' "伪装模式" "look=quic (look-site=${look_site:-none})"
  elif [[ "$obfs" == "true" ]]; then
    printf '  %-14s : %s\n' "混淆模式" "obfs=true (obfs-prefix=${pref:-none})"
  else
    printf '  %-14s : %s\n' "混淆模式" "关闭"
  fi
  printf '  %-14s : %s\n' "FEC 纠错" "${fec:-false}"
  printf '  %-14s : %s\n' "TUN 网段" "${tun_addr:-10.9.0.1/24}"
  [[ -n "$max_rate" ]] && printf '  %-14s : %s\n' "速率上限" "$max_rate"
  echo
  msg "$(_green '分享链接 (FlClash / Concord 直接导入):')"
  printf '  %s\n\n' "$url"
  msg "$(_green 'FlClash / Clash YAML 节点配置:')"
  print_clash_yaml "$name" "$toml" "$envf" "$host" | sed 's/^/  /'
  echo
}

cmd_url() {
  local rec host
  rec="$(resolve_instance "${1:-}")"
  IFS='|' read -r name unit toml envf <<<"$rec"
  host="$(get_public_ip)"
  build_share_url "$name" "$toml" "$envf" "$host"
}

cmd_qr() {
  local url
  url="$(cmd_url "${1:-}")"
  if command -v qrencode >/dev/null 2>&1; then
    qrencode -t ANSIUTF8 "$url"
  else
    warn "未安装 qrencode（可通过 apt/yum install qrencode 安装），以下输出链接:"
  fi
  printf '%s\n' "$url"
}

cmd_clash() {
  local rec host
  rec="$(resolve_instance "${1:-}")"
  IFS='|' read -r name unit toml envf <<<"$rec"
  host="$(get_public_ip)"
  print_clash_yaml "$name" "$toml" "$envf" "$host"
}

ensure_default_unit() {
  if [[ ! -f /etc/systemd/system/tsubasa.service ]]; then
    cat > /etc/systemd/system/tsubasa.service <<'EOF'
[Unit]
Description=tsubasa relay server
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
EnvironmentFile=/etc/tsubasa/tsubasa.env
ExecStart=/opt/tsubasa/tsubasa-tun -config /etc/tsubasa/server.toml
ExecReload=/bin/kill -HUP $MAINPID
Restart=on-failure
RestartSec=3
KillSignal=SIGTERM
TimeoutStopSec=20
LimitNOFILE=1048576

[Install]
WantedBy=multi-user.target
EOF
  fi
  if [[ ! -f /etc/systemd/system/tsubasa@.service ]]; then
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
  fi
  systemctl daemon-reload
}

get_free_tun_name() {
  local i dev
  for ((i = 1; i < 64; i++)); do
    dev="tsub${i}"
    [[ -d "/sys/class/net/${dev}" ]] && continue
    if grep -qE "^[[:space:]]*tun[[:space:]]*=[[:space:]]*\"${dev}\"" "${ETC_DIR}"/*.toml 2>/dev/null; then
      continue
    fi
    printf '%s\n' "$dev"
    return 0
  done
  err "未找到可用的 tsub TUN 网卡名"
}

cmd_add() {
  require_root
  local mode="${1:-}" ports="${2:-}" pw="${3:-}" name="${4:-}" sni="${5:-www.cloudflare.com}"

  if [[ -z "$mode" ]]; then
    if [[ -t 0 ]]; then
      msg "$(_cyan '选择协议预设:')"
      msg "  1. obfs-plain (推荐: 8 端口多路径 + 无前缀混淆 + FEC)"
      msg "  2. quic       (QUIC 伪装 + 回落站点 + FEC)"
      msg "  3. plain      (纯加密无混淆 + FEC)"
      msg "  4. obfs-tls   (TLS 前缀混淆 + FEC，兼容旧配置，313 起不推荐)"
      local pick
      read -r -p "请选择 [1-4] (默认 1): " pick
      case "${pick:-1}" in
        1) mode="obfs-plain" ;;
        2) mode="quic" ;;
        3) mode="plain" ;;
        4) mode="obfs-tls" ;;
        *) err "无效选项" ;;
      esac
    else
      mode="obfs-plain"
    fi
  fi

  case "$mode" in
    obfs-tls|obfs|tls)   mode="obfs-tls" ;;
    obfs-plain|plain-obfs) mode="obfs-plain" ;;
    quic|look-quic)      mode="quic" ;;
    plain|none)          mode="plain" ;;
    *) err "不支持的预设模式: $mode（可选: obfs-tls | obfs-plain | quic | plain）" ;;
  esac

  if [[ -z "$ports" || "$ports" == "auto" ]]; then
    if [[ ! -f "${ETC_DIR}/server.toml" ]] && ! port_in_use 15300; then
      ports="15300-15307"
    else
      ports="$(get_free_port_range 8)"
    fi
    if [[ -t 0 && -z "${2:-}" ]]; then
      local input_ports
      read -r -p "UDP 端口或范围 (默认 ${ports}): " input_ports
      [[ -n "$input_ports" ]] && ports="$input_ports"
    fi
  fi
  ports="${ports#:}"
  [[ "$ports" =~ ^[0-9]+(-[0-9]+)?$ ]] || err "端口格式错误: $ports（示例: 15300 或 15300-15307）"

  if [[ -z "$pw" || "$pw" == "auto" ]]; then
    pw="$(gen_password)"
    if [[ -t 0 && -z "${3:-}" ]]; then
      local input_pw
      read -r -p "连接密码 (直接回车使用随机密码): " input_pw
      [[ -n "$input_pw" ]] && pw="$input_pw"
    fi
  fi

  if [[ "$mode" == "quic" && -t 0 && -z "${5:-}" ]]; then
    local input_sni
    read -r -p "QUIC 回落站点域名 (避免 google/youtube/facebook，默认 ${sni}): " input_sni
    [[ -n "$input_sni" ]] && sni="$input_sni"
  fi

  if [[ -z "$name" ]]; then
    if [[ ! -f "${ETC_DIR}/server.toml" && ! -f /etc/systemd/system/tsubasa.service ]]; then
      name="server"
    else
      name="${mode}-${ports%%-*}"
    fi
  fi
  [[ "$name" =~ ^[a-zA-Z0-9_-]+$ ]] || err "配置名称仅允许字母/数字/下划线/短横线: $name"

  mkdir -p "$ETC_DIR"
  ensure_default_unit

  local toml envf unit tun_subnet="10.9.0.1/24" tun_dev=""
  if [[ "$name" == "server" ]]; then
    toml="${ETC_DIR}/server.toml"
    envf="${ETC_DIR}/tsubasa.env"
    unit="tsubasa.service"
  else
    toml="${ETC_DIR}/${name}.toml"
    envf="${ETC_DIR}/${name}.env"
    unit="tsubasa@${name}.service"
    local octet=$(( (RANDOM % 200) + 10 ))
    tun_subnet="10.9.${octet}.1/24"
    tun_dev="$(get_free_tun_name)"
  fi

  {
    echo 'mode = "server"'
    echo "listen = \":${ports}\""
    [[ -n "$tun_dev" ]] && echo "tun = \"${tun_dev}\""
    echo "tun-addr = \"${tun_subnet}\""
    echo 'gateway = true'
    echo 'multi = true'
    echo 'streams = true'
    echo 'fec = true'
    case "$mode" in
      obfs-tls)
        echo 'obfs = true'
        echo 'obfs-prefix = "tls"'
        ;;
      obfs-plain)
        echo 'obfs = true'
        echo 'obfs-prefix = "none"'
        ;;
      quic)
        echo 'look = "quic"'
        echo "look-site = \"${sni%%:*}:443\""
        ;;
      plain)
        echo 'obfs = false'
        ;;
    esac
    echo 'v = true'
  } > "$toml"
  chmod 644 "$toml"

  umask 077
  printf 'TSUBASA_PASSWORD=%s\n' "$pw" > "$envf"
  chmod 600 "$envf"

  open_firewall "$ports"
  systemctl enable --now "$unit" >/dev/null 2>&1 || systemctl restart "$unit"
  sleep 1
  systemctl is-active --quiet "$unit" || err "服务 ${unit} 启动失败，请执行 'tb log ${name}' 排查"

  cmd_info "$name"
}

cmd_change() {
  require_root
  local name="${1:-}" opt="${2:-}" val="${3:-}" extra="${4:-}"
  local rec
  rec="$(resolve_instance "$name")"
  IFS='|' read -r inst unit toml envf <<<"$rec"

  if [[ -z "$opt" ]]; then
    [[ -t 0 ]] || err "用法: tb change <名称> <port|passwd|obfs|fec|look|sni|tun-addr|max-rate> [值]"
    msg "$(_cyan "更改配置 [${inst}] 选项:")"
    msg "  1. port      (监听端口/范围)"
    msg "  2. passwd    (连接密码)"
    msg "  3. obfs      (混淆: tls / plain / none)"
    msg "  4. fec       (纠错: on / off)"
    msg "  5. look      (伪装: quic / none)"
    msg "  6. tun-addr  (TUN 网段, 支持双栈如 10.9.0.1/24,fd09::1/64)"
    msg "  7. max-rate  (限速, 如 200M 或 none 清除)"
    local pick
    read -r -p "请选择 [1-7]: " pick
    case "$pick" in
      1) opt="port" ;; 2) opt="passwd" ;; 3) opt="obfs" ;; 4) opt="fec" ;;
      5) opt="look" ;; 6) opt="tun-addr" ;; 7) opt="max-rate" ;;
      *) err "无效选项" ;;
    esac
  fi

  case "$opt" in
    port)
      if [[ -z "$val" ]]; then
        read -r -p "输入新端口或范围 (auto 自动分配): " val
      fi
      [[ "$val" == "auto" ]] && val="$(get_free_port_range 8)"
      val="${val#:}"
      [[ "$val" =~ ^[0-9]+(-[0-9]+)?$ ]] || err "端口格式错误: $val"
      toml_set "$toml" listen "\":${val}\""
      open_firewall "$val"
      ;;
    passwd|password)
      if [[ -z "$val" ]]; then
        read -r -p "输入新密码 (auto 随机生成): " val
      fi
      [[ -z "$val" || "$val" == "auto" ]] && val="$(gen_password)"
      umask 077
      printf 'TSUBASA_PASSWORD=%s\n' "$val" > "$envf"
      chmod 600 "$envf"
      ;;
    obfs)
      if [[ -z "$val" ]]; then
        read -r -p "混淆模式 (tls | plain | none): " val
      fi
      case "$val" in
        tls)
          toml_del "$toml" look
          toml_del "$toml" look-site
          toml_set "$toml" obfs "true"
          toml_set "$toml" obfs-prefix '"tls"'
          ;;
        plain|on|true)
          toml_del "$toml" look
          toml_del "$toml" look-site
          toml_set "$toml" obfs "true"
          toml_set "$toml" obfs-prefix '"none"'
          ;;
        none|off|false)
          toml_set "$toml" obfs "false"
          toml_del "$toml" obfs-prefix
          ;;
        *) err "不支持的 obfs 值: $val" ;;
      esac
      ;;
    fec)
      if [[ -z "$val" ]]; then
        read -r -p "启用 FEC? (on | off): " val
      fi
      case "$val" in
        on|true|1)   toml_set "$toml" fec "true" ;;
        off|false|0) toml_set "$toml" fec "false" ;;
        *) err "请输入 on 或 off" ;;
      esac
      ;;
    look|sni)
      if [[ "$opt" == "look" ]]; then
        [[ -n "$val" ]] || read -r -p "伪装模式 (quic | none): " val
        if [[ "$val" == "quic" ]]; then
          local sni="$extra"
          [[ -z "$sni" && -t 0 ]] && read -r -p "回落站点域名 (默认 www.cloudflare.com): " sni
          sni="${sni:-www.cloudflare.com}"
          toml_del "$toml" obfs
          toml_del "$toml" obfs-prefix
          toml_set "$toml" look '"quic"'
          toml_set "$toml" look-site "\"${sni%%:*}:443\""
        else
          toml_del "$toml" look
          toml_del "$toml" look-site
        fi
      else
        [[ -n "$val" ]] || read -r -p "回落站点域名 (如 www.cloudflare.com): " val
        toml_set "$toml" look-site "\"${val%%:*}:443\""
      fi
      ;;
    tun-addr)
      [[ -n "$val" ]] || read -r -p "TUN 网段 (如 10.9.0.1/24 或 10.9.0.1/24,fd09::1/64): " val
      [[ -n "$val" ]] || err "tun-addr 不能为空"
      toml_set "$toml" tun-addr "\"${val}\""
      ;;
    max-rate)
      [[ -n "$val" ]] || read -r -p "限速 (如 200M，输入 none 取消): " val
      if [[ -z "$val" || "$val" == "none" || "$val" == "off" ]]; then
        toml_del "$toml" max-rate
      else
        toml_set "$toml" max-rate "\"${val}\""
      fi
      ;;
    *)
      err "未知更改项: $opt"
      ;;
  esac

  systemctl restart "$unit"
  sleep 1
  systemctl is-active --quiet "$unit" || err "重启 ${unit} 失败，请检查 'tb log ${inst}'"
  msg "$(_green '配置已更新并重启生效!')"
  cmd_info "$inst"
}

cmd_del() {
  require_root
  local rec
  rec="$(resolve_instance "${1:-}")"
  IFS='|' read -r inst unit toml envf <<<"$rec"

  if [[ -t 0 && "${2:-}" != "-y" ]]; then
    local yn
    read -r -p "确认删除配置 '${inst}' (${unit})? [y/N]: " yn
    [[ "$yn" =~ ^[yY]$ ]] || { msg "已取消"; return 0; }
  fi

  systemctl disable --now "$unit" >/dev/null 2>&1 || true
  rm -f "$toml"
  if [[ "$envf" != "${ETC_DIR}/tsubasa.env" || "$unit" == "tsubasa.service" ]]; then
    rm -f "$envf"
  fi
  if [[ "$unit" != tsubasa@*.service ]]; then
    rm -f "/etc/systemd/system/${unit}"
  fi
  systemctl daemon-reload
  msg "$(_green "已删除配置: ${inst}")"
}

cmd_service() {
  require_root
  local action="$1" target="${2:-}"
  if [[ -n "$target" ]]; then
    local rec
    rec="$(resolve_instance "$target")"
    IFS='|' read -r inst unit _ _ <<<"$rec"
    systemctl "$action" "$unit"
    local st_now
    st_now="$(systemctl is-active "$unit" 2>/dev/null || true)"; st_now="${st_now:-stopped}"
    msg "$(_green "${action} ${unit} 完成 (${st_now})")"
    return 0
  fi
  local line
  while IFS= read -r line; do
    [[ -n "$line" ]] || continue
    IFS='|' read -r inst unit _ _ <<<"$line"
    systemctl "$action" "$unit" || true
    local st_now
    st_now="$(systemctl is-active "$unit" 2>/dev/null || true)"; st_now="${st_now:-stopped}"
    msg "  ${unit}: ${st_now}"
  done < <(list_instances)
}

cmd_status() {
  local core_ver
  core_ver="$("$BIN_PATH" -version 2>/dev/null || echo '未安装')"
  msg "$(_cyan "tsubasa 管理脚本 ${SH_VER}")"
  msg "核心版本: ${core_ver}"
  echo
  cmd_list
  echo
  local sockets
  sockets="$(ss -H -lunp 2>/dev/null | grep tsubasa-tun || true)"
  if [[ -n "$sockets" ]]; then
    msg "$(_cyan '当前监听 UDP 端口:')"
    printf '%s\n' "$sockets" | awk '{print "  " $4}'
  fi
}

cmd_log() {
  local rec
  rec="$(resolve_instance "${1:-}")"
  IFS='|' read -r inst unit _ _ <<<"$rec"
  journalctl -u "$unit" -n 50 -f --no-pager
}

cmd_bbr() {
  require_root
  cat > /etc/sysctl.d/99-tsubasa.conf <<'EOF'
net.core.default_qdisc = fq
net.ipv4.tcp_congestion_control = bbr
net.core.rmem_max = 16777216
net.core.wmem_max = 16777216
net.core.rmem_default = 2097152
net.core.wmem_default = 2097152
net.ipv4.ip_forward = 1
EOF
  sysctl --system >/dev/null 2>&1 || sysctl -p /etc/sysctl.d/99-tsubasa.conf >/dev/null 2>&1 || true
  msg "$(_green '已应用 BBR 与 16MB UDP 缓冲区优化:')"
  sysctl net.ipv4.tcp_congestion_control net.core.default_qdisc net.core.rmem_max net.core.wmem_max 2>/dev/null || true
}

cmd_update() {
  require_root
  local what="${1:-all}" tag="${2:-latest}"
  local arch base_url raw_base
  arch="$(detect_arch)"
  raw_base="https://raw.githubusercontent.com/${REPO}/${BRANCH}/deploy/tsubasa"

  if [[ "$what" == "core" || "$what" == "all" ]]; then
    local asset="tsubasa-tun-linux-${arch}"
    if [[ "$tag" == "latest" ]]; then
      base_url="https://github.com/${REPO}/releases/latest/download"
    else
      base_url="https://github.com/${REPO}/releases/download/${tag}"
    fi
    local tmp_bin tmp_sums expected actual
    tmp_bin="$(mktemp "${INSTALL_DIR}/.tsubasa-tun.XXXXXX")"
    tmp_sums="$(mktemp)"
    trap 'rm -f "$tmp_bin" "$tmp_sums"' RETURN
    msg "$(_cyan "正在下载 ${asset} (${tag})...")"
    download_file "${base_url}/${asset}" "$tmp_bin" || err "下载 ${asset} 失败"
    if download_file "${base_url}/SHA256SUMS" "$tmp_sums" 2>/dev/null; then
      expected="$(awk -v f="$asset" '$2 == f {print $1; exit}' "$tmp_sums")"
      if [[ -n "$expected" ]]; then
        actual="$(sha256sum "$tmp_bin" | awk '{print $1}')"
        [[ "$actual" == "$expected" ]] || err "SHA256 校验失败"
      fi
    fi
    chmod 755 "$tmp_bin"
    "$tmp_bin" -version >/dev/null 2>&1 || err "新二进制无法运行"
    [[ -f "$BIN_PATH" ]] && cp -f "$BIN_PATH" "${BIN_PATH}.bak"
    mv -f "$tmp_bin" "$BIN_PATH"
    ln -sf "$BIN_PATH" /usr/local/bin/tsubasa-tun
    msg "$(_green "核心已更新: $("$BIN_PATH" -version)")"
    cmd_service restart
  fi

  if [[ "$what" == "sh" || "$what" == "script" || "$what" == "all" ]]; then
    local tmp_sh
    tmp_sh="$(mktemp "${SH_DIR}/.tsubasa.sh.XXXXXX")"
    msg "$(_cyan '正在更新管理脚本...')"
    download_file "${raw_base}/tsubasa.sh" "$tmp_sh" || err "下载 tsubasa.sh 失败"
    chmod 755 "$tmp_sh"
    mv -f "$tmp_sh" "${SH_DIR}/tsubasa.sh"
    ln -sf "${SH_DIR}/tsubasa.sh" "$CLI_BIN"
    ln -sf "${SH_DIR}/tsubasa.sh" "$CLI_ALIAS"
    msg "$(_green '管理脚本已更新')"
  fi
}

cmd_uninstall() {
  require_root
  if [[ -t 0 && "${1:-}" != "-y" ]]; then
    local yn
    read -r -p "确认卸载 tsubasa 核心与所有服务? [y/N]: " yn
    [[ "$yn" =~ ^[yY]$ ]] || { msg "已取消"; return 0; }
  fi
  local line
  while IFS= read -r line; do
    [[ -n "$line" ]] || continue
    IFS='|' read -r _ unit _ _ <<<"$line"
    systemctl disable --now "$unit" >/dev/null 2>&1 || true
    [[ "$unit" != tsubasa@*.service ]] && rm -f "/etc/systemd/system/${unit}"
  done < <(list_instances || true)
  rm -f /etc/systemd/system/tsubasa@.service /etc/systemd/system/tsubasa.service
  systemctl daemon-reload
  rm -f "$CLI_BIN" "$CLI_ALIAS" /usr/local/bin/tsubasa-tun
  rm -rf "$INSTALL_DIR" "$SH_DIR"
  if [[ "${1:-}" == "--purge" ]]; then
    rm -rf "$ETC_DIR"
  elif [[ -t 0 ]]; then
    local purge
    read -r -p "是否同时删除配置目录 ${ETC_DIR}? [y/N]: " purge
    [[ "$purge" =~ ^[yY]$ ]] && rm -rf "$ETC_DIR"
  fi
  msg "$(_green 'tsubasa 已卸载完成')"
}

show_help() {
  cat <<EOF
$(_cyan "tsubasa 管理脚本 ${SH_VER}") (参考 233boy 交互风格)
用法: tsubasa|tb <命令> [参数...]

基本:
  v, version                          显示脚本与核心版本
  ip                                  显示当前服务器公网 IP
  get-port [数量]                     查找空闲 UDP 端口范围 (默认 8 个)
  gen-pass                            生成随机高强度密码

配置:
  a, add [模式] [端口] [密码] [名称]  添加配置 (obfs-tls | obfs-plain | quic | plain)
  c, change [名称] [选项] [值]        修改配置 (port/passwd/obfs/fec/look/sni/tun-addr/max-rate)
  port [名称] [端口|auto]             快捷修改监听端口
  passwd [名称] [密码|auto]           快捷修改连接密码
  obfs [名称] [tls|plain|none]        快捷切换混淆模式
  fec [名称] [on|off]                 快捷开关 FEC
  d, del [名称]                       删除配置
  ls, list                            列出全部配置与状态
  i, info [名称]                      查看配置详情、分享链接与 FlClash YAML
  url [名称]                          仅输出 tsubasa:// 分享链接
  qr [名称]                           显示终端二维码
  clash [名称]                        仅输出 FlClash/Clash YAML 节点片段

管理:
  s, status                           查看服务状态与监听端口
  start | stop | restart [名称]       启动 / 停止 / 重启服务
  log [名称]                          查看实时运行日志
  bbr                                 开启 BBR 与 16MB UDP 缓冲区调优
  u, update [core|sh|all] [tag]       更新核心或管理脚本
  un, uninstall [--purge]             卸载 tsubasa
  h, help                             显示本帮助
EOF
}

show_menu() {
  local ver
  ver="$("$BIN_PATH" -version 2>/dev/null | awk '{print $2}' || echo '未安装')"
  clear 2>/dev/null || true
  msg "============================================="
  msg "  $(_cyan "tsubasa 一键管理脚本 ${SH_VER}")  $(_gray "(core: ${ver})")"
  msg "============================================="
  cmd_list
  echo
  msg "  $(_green '1.') 添加配置 (add)"
  msg "  $(_green '2.') 修改配置 (change)"
  msg "  $(_green '3.') 查看配置与分享链接 (info)"
  msg "  $(_green '4.') 查看二维码 (qr)"
  msg "  $(_green '5.') 删除配置 (del)"
  msg "  $(_green '6.') 启动 / 停止 / 重启服务"
  msg "  $(_green '7.') 查看实时日志 (log)"
  msg "  $(_green '8.') 开启 BBR + UDP 缓冲区调优 (bbr)"
  msg "  $(_green '9.') 更新核心与脚本 (update)"
  msg "  $(_red '10.') 卸载 (uninstall)"
  msg "  $(_gray '0.') 退出"
  echo
  local pick
  read -r -p "请选择 [0-10]: " pick
  case "${pick:-0}" in
    1) cmd_add ;;
    2) cmd_change ;;
    3) cmd_info ;;
    4) cmd_qr ;;
    5) cmd_del ;;
    6)
      local act
      read -r -p "操作 (start | stop | restart，默认 restart): " act
      cmd_service "${act:-restart}"
      ;;
    7) cmd_log ;;
    8) cmd_bbr ;;
    9) cmd_update all ;;
    10) cmd_uninstall ;;
    0) exit 0 ;;
    *) warn "无效选项" ;;
  esac
}

has_instance_name() {
  local want="$1" line name unit
  while IFS= read -r line; do
    [[ -n "$line" ]] || continue
    IFS='|' read -r name unit _ _ <<<"$line"
    if [[ "$name" == "$want" || "$unit" == "$want" || "$unit" == "${want}.service" ]]; then
      return 0
    fi
  done < <(list_instances)
  return 1
}

cmd_quick_change() {
  local opt="$1"
  shift || true
  if (($# >= 1)) && ! has_instance_name "$1"; then
    cmd_change "" "$opt" "$@"
  else
    local inst="${1:-}"
    shift || true
    cmd_change "$inst" "$opt" "$@"
  fi
}

main() {
  local sub="${1:-}"
  shift || true
  case "$sub" in
    "")                  show_menu ;;
    v|version)           msg "script ${SH_VER}"; "$BIN_PATH" -version ;;
    ip)                  get_public_ip ;;
    get-port)            get_free_port_range "${1:-8}" ;;
    gen-pass)            gen_password ;;
    a|add)               cmd_add "$@" ;;
    c|change|config)     cmd_change "$@" ;;
    port)                cmd_quick_change port "$@" ;;
    passwd|password)     cmd_quick_change passwd "$@" ;;
    obfs)                cmd_quick_change obfs "$@" ;;
    look)                cmd_quick_change look "$@" ;;
    sni)                 cmd_quick_change sni "$@" ;;
    fec)                 cmd_quick_change fec "$@" ;;
    d|del|rm)            cmd_del "$@" ;;
    ls|list)             cmd_list ;;
    i|info)              cmd_info "$@" ;;
    url)                 cmd_url "$@" ;;
    qr)                  cmd_qr "$@" ;;
    clash|yaml)          cmd_clash "$@" ;;
    s|status)            cmd_status ;;
    start|stop|restart)  cmd_service "$sub" "$@" ;;
    log)                 cmd_log "$@" ;;
    bbr)                 cmd_bbr ;;
    u|update)            cmd_update "$@" ;;
    un|uninstall)        cmd_uninstall "$@" ;;
    h|help|-h|--help)    show_help ;;
    *)                   warn "未知命令: $sub"; show_help; exit 1 ;;
  esac
}

main "$@"
