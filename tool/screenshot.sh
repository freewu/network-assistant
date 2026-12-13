#!/bin/sh
# 重新生成 README / 官网用的截图（docs/screenshots/*.png）。
#
# 用法：
#   tool/screenshot.sh            # 端口默认 8765（just shots 会先 build-web）
#   tool/screenshot.sh 9000       # 指定端口
#   tool/screenshot.sh --site     # 只拍官网用的手机竖屏截图（docs/shots）
#   tool/screenshot.sh --check    # 只校验文件是否齐全（CI / just shots-check）
#
# 说明：
#   * 页面来自 build/web（先跑 just build-web；离线构建，避免 CDN 不通截出白屏）；
#   * 无头 Chrome 会把 --window-size 的最小宽度夹到约 500，所以每张截图都把 App
#     装进一个尺寸精确的 iframe（build/web/_shot_frame.html）里再拍，iframe 的
#     视口就是真实视口，右侧内容不会被切掉；
#   * README 截图走桌面布局 1440×900（另附浅色 / 英文 / 繁中 / 手机 414×896），
#     官网截图走手机竖屏 390×844、2 倍像素密度，一张工具一张，卡片里看得清；
#   * 每张至少 20 KB，否则视为半截图并重试，最多三次。
set -eu

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
MODE="shots"
PORT="${1:-8765}"
case "${1:-}" in
  --check)
    MODE="check"
    PORT="8765"
    ;;
  --site)
    MODE="site"
    PORT="8765"
    ;;
  [0-9]*)
    PORT="$1"
    ;;
  "")
    ;;
  *)
    echo "未知参数：$1（可用：端口号、--check）" >&2
    exit 2
    ;;
esac
URL="http://localhost:$PORT"

TOOL_IDS="ip_calc subnet_split vlsm subnet_sheet mask_tool cidr_overlap dhcp_pool \
ipv6_tool ip_check ip_sort ip_protocol route_sum route_priority \
vlan_planner vlan_check mac_tool bandwidth bdp dns_servers"

# README 截图清单：文件名|窗口尺寸|URL
plan_readme() {
  echo "calculator|1440,900|index.html"
  echo "tools|1440,900|index.html?page=tools"
  for id in $TOOL_IDS; do
    echo "$id|1440,900|index.html?page=tools&tool=$id"
  done
  echo "settings|1440,2220|index.html?page=settings"
  echo "light|1440,900|index.html?theme=light"
  echo "english|1440,900|index.html?page=tools&tool=cidr_overlap&lang=en"
  echo "zh-hant|1440,900|index.html?page=tools&tool=dhcp_pool&lang=zh-Hant"
  echo "mobile|414,896|index.html"
}

# 官网截图清单：手机竖屏，一张工具一张（out_dir 见 shoot_plan）
plan_site() {
  echo "calculator|390,844|index.html"
  echo "tools|390,844|index.html?page=tools"
  for id in $TOOL_IDS; do
    echo "$id|390,844|index.html?page=tools&tool=$id"
  done
  echo "settings|390,844|index.html?page=settings"
}

# 校验模式：不启动浏览器，只看文件是否齐全
if [ "$MODE" = "check" ]; then
  missing=0
  total=0
  for dir in docs/screenshots docs/shots; do
    for name in $(case "$dir" in
      *screenshots*) plan_readme ;;
      *) plan_site ;;
    esac | cut -d'|' -f1); do
      total=$((total + 1))
      file="$ROOT/$dir/$name.png"
      bytes=$(wc -c <"$file" 2>/dev/null || echo 0)
      if [ "$bytes" -lt 20000 ]; then
        echo "✗ 缺少或异常：$dir/$name.png（${bytes} 字节）"
        missing=$((missing + 1))
      fi
    done
  done
  if [ "$missing" -gt 0 ]; then
    echo "✗ 共 $missing / $total 张截图缺失，请执行 just shots"
    exit 1
  fi
  echo "✓ 截图齐全：$total 张（docs/screenshots + docs/shots）"
  exit 0
fi

is_wsl() {
  grep -qi microsoft /proc/version 2>/dev/null
}

case "$(uname -s)" in
  MINGW* | MSYS* | CYGWIN*)
    CHROME="C:/Program Files/Google/Chrome/Application/chrome.exe"
    ;;
  *)
    if [ -x "/mnt/c/Program Files/Google/Chrome/Application/chrome.exe" ]; then
      CHROME="/mnt/c/Program Files/Google/Chrome/Application/chrome.exe"
    else
      CHROME="$(command -v google-chrome || command -v chromium || echo "")"
    fi
    ;;
esac
[ -n "$CHROME" ] || {
  echo "✗ 未找到 Chrome，可手动截图到 docs/screenshots/ 与 docs/shots/ 下"
  exit 1
}

# Windows 版 Chrome 需要 Windows 风格的文件路径
win_path() {
  if is_wsl; then
    wslpath -w "$1"
  else
    cygpath -w "$1"
  fi
}

[ -d "$ROOT/build/web" ] || {
  echo "✗ 缺少 build/web，请先执行 just build-web"
  exit 1
}

FRAME_FILE="$ROOT/build/web/_shot_frame.html"
write_frame() {
  cat >"$FRAME_FILE" <<'HTML'
<!doctype html>
<html>
  <head>
    <meta charset="utf-8" />
    <title>shot frame</title>
    <style>
      html,
      body {
        margin: 0;
        padding: 0;
        overflow: hidden;
        background: #0a0e14;
      }
      iframe {
        display: block;
        border: 0;
        background: transparent;
      }
    </style>
  </head>
  <body>
    <iframe id="frame" width="390" height="844"></iframe>
    <script>
      const params = new URLSearchParams(location.search);
      const frame = document.getElementById('frame');
      frame.width = params.get('w') || 390;
      frame.height = params.get('h') || 844;
      frame.src = params.get('u') || 'index.html';
    </script>
  </body>
</html>
HTML
}

# 内层页面地址要塞进 iframe 页面的查询参数里，问号与 & 必须转义
urlencode_path() {
  printf '%s' "$1" | sed -e 's/%/%25/g' -e 's/?/%3F/g' -e 's/&/%26/g' -e 's/=/%3D/g' -e 's/#/%23/g'
}

TMP_PROFILE="$(mktemp -d)"
PROFILE_DIR="$(win_path "$TMP_PROFILE")"
SERVER_PID=""
cleanup() {
  if [ -n "$SERVER_PID" ]; then kill "$SERVER_PID" 2>/dev/null || true; fi
  rm -rf "$TMP_PROFILE"
  rm -f "$FRAME_FILE"
}
trap cleanup EXIT

# 复用已有服务器，否则临时起一个（仅本机）
if ! curl -fsS --max-time 5 "$URL/index.html" >/dev/null 2>&1; then
  if command -v python3 >/dev/null 2>&1; then
    python3 -m http.server "$PORT" --directory "$ROOT/build/web" >/dev/null 2>&1 &
  else
    python -m http.server "$PORT" --directory "$ROOT/build/web" >/dev/null 2>&1 &
  fi
  SERVER_PID=$!
  for _ in $(seq 1 40); do
    curl -fsS --max-time 2 "$URL/index.html" >/dev/null 2>&1 && break
    sleep 0.5
  done
  curl -fsS --max-time 2 "$URL/index.html" >/dev/null 2>&1 || {
    echo "✗ 静态服务器启动失败"
    exit 1
  }
  echo "静态服务器：$URL (pid $SERVER_PID)"
fi

write_frame

shoot() {
  out_dir="$1"
  name="$2"
  size="$3"
  path="$4"
  out="$ROOT/$out_dir/$name.png"
  url="$URL/_shot_frame.html?w=${size%,*}&h=${size#*,}&u=$(urlencode_path "$path")"
  echo "› $out_dir/$name.png ($size)"
  attempt=1
  bytes=0
  while [ "$attempt" -le 3 ]; do
    timeout 90 "$CHROME" \
      --headless=new --no-sandbox --hide-scrollbars \
      --no-first-run --no-default-browser-check \
      --user-data-dir="$PROFILE_DIR/shot-$name" \
      --window-size="$size" --virtual-time-budget=60000 \
      --screenshot="$(win_path "$out")" \
      "$url" </dev/null >/dev/null 2>&1 || true
    bytes=$(wc -c <"$out" 2>/dev/null || echo 0)
    [ "$bytes" -ge 20000 ] && break
    echo "  … 第 $attempt 次只有 ${bytes} 字节，重试"
    attempt=$((attempt + 1))
  done
  if [ "$bytes" -lt 20000 ]; then
    echo "  ✗ 截图异常（${bytes} 字节），请重试"
    exit 1
  fi
  echo "  ✓ ${bytes} 字节"
}

# 先把清单读进文件：循环体里要起 Chrome，别让它抢走循环的 stdin
shoot_plan() {
  out_dir="$1"
  plan="$2"
  mkdir -p "$ROOT/$out_dir"
  plan_file="$TMP_PROFILE/plan-$(echo "$out_dir" | tr '/' '-').txt"
  "$plan" >"$plan_file"
  while IFS='|' read -r name size path; do
    shoot "$out_dir" "$name" "$size" "$path"
  done <"$plan_file"
}

case "$MODE" in
  site)
    shoot_plan docs/shots plan_site
    echo "✓ 官网截图已更新：docs/shots"
    ;;
  *)
    shoot_plan docs/screenshots plan_readme
    shoot_plan docs/shots plan_site
    echo "✓ 截图已更新：docs/screenshots + docs/shots"
    ;;
esac
