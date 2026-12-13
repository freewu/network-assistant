# network-assistant —— Flutter 网工助手（子网 / VLAN / 路由 / 带宽工具集）
#
#   常用：just test · just analyze · just run · just build-web
#   列表：直接执行 just（不带参数）
#   说明：在 WSL 中会自动通过 cmd.exe 调用 Windows 侧的 flutter / dart

set shell := ["bash", "-uc"]
# Windows 上用 Git Bash 的 sh（勿用 bash：PATH 里的 bash.exe 通常是 WSL 的，
# 那样会以 Linux 路径执行 flutter 的 shell 脚本而报 $'\r' 错误）
set windows-shell := ["sh", "-uc"]

# 项目根目录与本地预览端口
root := justfile_directory()
port := "8765"

# ---------------------------------------------------------------- 运行环境
wsl := if os() == "linux" {
  `grep -qi microsoft /proc/version 2>/dev/null && echo 1 || echo 0`
} else {
  "0"
}
# 在 WSL 中把当前目录换算成 Windows 路径后再调用可执行文件；Windows 原生
# shell 里直接调 flutter.bat（`cmd.exe /c flutter` 会被 MSYS 把 /c 转成 C:\
# 而退化成交互式 cmd，只打出 banner；flutter 本身是 shell 脚本，直接执行也会
# 撞上 WSL 的 bash，所以固定走 .bat）。
flutter := if wsl == "1" {
  '_fl() { WSLENV="JAVA_HOME:ANDROID_HOME:ANDROID_SDK_ROOT:${WSLENV:-}" cmd.exe /c "cd /d $(wslpath -w "$PWD") && flutter $*"; }; _fl'
} else if os() == "windows" {
  "flutter.bat"
} else {
  "flutter"
}
dart := if wsl == "1" {
  '_dt() { cmd.exe /c "cd /d $(wslpath -w "$PWD") && dart $*"; }; _dt'
} else if os() == "windows" {
  "dart.bat"
} else {
  "dart"
}
python := if os() == "windows" { "python" } else { "python3" }
# 辅助脚本解释器：Windows 下用 Git Bash 的 sh
sh := if os() == "windows" { "sh" } else { "bash" }
chrome := if os() == "windows" {
  '"C:/Program Files/Google/Chrome/Application/chrome.exe"'
} else if path_exists("/mnt/c/Program Files/Google/Chrome/Application/chrome.exe") == "true" {
  '"/mnt/c/Program Files/Google/Chrome/Application/chrome.exe"'
} else {
  "google-chrome"
}

# ---------------------------------------------------------------- 默认
# 列出全部命令
default:
    @just --list

# ---------------------------------------------------------------- 开发
# 拉取依赖（flutter pub get）
[group('开发')]
deps:
    @{{flutter}} pub get

# 升级依赖（flutter pub upgrade）
[group('开发')]
upgrade:
    @{{flutter}} pub upgrade

# 运行应用，可附加参数：just run -d chrome
[group('开发')]
run *args:
    @{{flutter}} run {{args}}

# 在 Chrome 中调试 Web 版（CanvasKit 与字体用本地副本，断网也能调试）
[group('开发')]
web: web-fonts
    @{{flutter}} run -d chrome --no-web-resources-cdn

# 在 Windows 桌面上调试
[group('开发')]
windows:
    @{{flutter}} run -d windows

# 在 Android 设备 / 模拟器上调试（自动选中第一个 Android 目标）
[group('开发')]
android:
    @. tool/android-env.sh; \
      id=$({{flutter}} devices --machine | {{python}} tool/android_target.py device); \
      [ -n "$id" ] || { \
        echo "✗ 没有检测到 Android 设备或模拟器。"; \
        echo "  · 真机：设置里打开「开发者选项 → USB 调试」，插入后允许本机调试"; \
        echo "  · 模拟器：先 just emulator 启动一个 AVD，再回来运行 just android"; \
        exit 1; }; \
      echo "  目标设备：$id"; \
      {{flutter}} run -d "$id"

# 启动 Android 模拟器（默认第一个 AVD）
[group('开发')]
emulator avd="":
    @. tool/android-env.sh; \
      id={{avd}}; \
      [ -n "$id" ] || id=$({{flutter}} emulators | {{python}} tool/android_target.py emulator); \
      [ -n "$id" ] || { \
        echo "✗ 没有可用的 AVD。"; \
        echo "  查看已有模拟器：{{flutter}} emulators"; \
        exit 1; }; \
      echo "  启动模拟器：$id"; \
      {{flutter}} emulators --launch "$id"

# 列出可用设备
[group('开发')]
devices:
    @{{flutter}} devices

# 查看环境诊断
[group('开发')]
doctor:
    @{{flutter}} doctor

# ---------------------------------------------------------------- 质量
# 静态分析（flutter analyze）
[group('质量')]
analyze:
    @{{flutter}} analyze

# 格式化源码（dart format）
[group('质量')]
fmt:
    @{{dart}} format lib test

# 检查格式（CI 用，不修改文件）
[group('质量')]
fmt-check:
    @{{dart}} format --output=none --set-exit-if-changed lib test

# 全部测试，可按名称过滤：just test 路由
[group('质量')]
test filter="":
    @{{flutter}} test {{ if filter == "" { "" } else { "--name '" + filter + "'" } }}

# 网络计算核心（IPv4 / IPv6 / 数字格式化）
[group('质量')]
test-core:
    @{{flutter}} test test/core_test.dart test/ip_test.dart

# 工具算法与文案完整性
[group('质量')]
test-tools:
    @{{flutter}} test test/tools_test.dart

# 工具页冒烟测试（五种语言各渲染一遍全部工具）
[group('质量')]
test-widget:
    @{{flutter}} test test/smoke_test.dart

# 生成覆盖率数据（coverage/lcov.info）
[group('质量')]
cover:
    @{{flutter}} test --coverage
    @echo "覆盖率报告：coverage/lcov.info"

# 提交前检查：格式 + 分析 + 测试 + 辅助脚本自检
[group('质量')]
check: fmt-check analyze test tool-check
    @echo "✓ 检查全部通过"

# ---------------------------------------------------------------- 构建
# 构建 Web 产物到 build/web（完全自包含：CanvasKit 与字体都在本地）
[group('构建')]
build-web: web-fonts
    @{{flutter}} build web --release --no-web-resources-cdn
    @grep -q '"useLocalCanvasKit":true' build/web/flutter_bootstrap.js \
      || { echo "✗ CanvasKit 仍在用 CDN，请检查 --no-web-resources-cdn"; exit 1; }
    @rm -rf build/web/fonts && mkdir -p build/web/fonts && cp -R web/fonts/. build/web/fonts/
    @echo "✓ Web 产物自包含：CanvasKit 与字体都在本地"

# 构建使用 Google CDN 的 Web 产物（体积小，需要能访问 gstatic）
[group('构建')]
build-web-cdn:
    @{{flutter}} build web --release

# 下载 Web 离线字体到 web/fonts/（Roboto + Noto Sans SC 等，约 3 MB）
[group('构建')]
web-fonts:
    @{{python}} tool/web_fonts.py

# 构建 Android APK（缺少 Android SDK / JDK 时给出提示）
[group('构建')]
build-apk:
    @. tool/android-env.sh; \
      {{flutter}} build apk --release || { \
        echo ""; \
        echo "✗ APK 构建失败。"; \
        echo "  Flutter 报 Android SDK / JDK 相关错误时："; \
        echo "   1) 安装 Android Studio（自带 SDK 与 JDK 17+）"; \
        echo '   2) 设置 ANDROID_HOME = %LOCALAPPDATA%\Android\Sdk 与 JAVA_HOME'; \
        echo "   3) 接受许可：flutter doctor --android-licenses"; \
        exit 1; }; \
      echo "✓ APK 输出：build/app/outputs/flutter-apk/app-release.apk"

# 构建 Windows 桌面版
[group('构建')]
build-windows:
    @{{flutter}} build windows --release

# 构建 Web + APK
[group('构建')]
build: build-web build-apk

# CI 流水线：依赖 → 检查 → 构建
[group('构建')]
ci: deps check build-web
    @echo "✓ CI 完成"

# ---------------------------------------------------------------- 工具
# 根据 logo.jpg 重新生成各平台应用图标（需 python3 + Pillow）
[group('工具')]
icons:
    @{{sh}} tool/with_pillow.sh tool/generate_icons.py

# 检查图标是否齐全（CI 可用）
[group('工具')]
icons-check:
    @{{sh}} tool/with_pillow.sh tool/generate_icons.py --check

# 自检 justfile 用到的 Python 辅助脚本（CI 可用）
[group('工具')]
tool-check:
    @{{sh}} tool/with_pillow.sh --selftest
    @{{sh}} tool/with_pillow.sh tool/generate_icons.py --selftest
    @{{python}} tool/android_target.py --selftest
    @{{python}} tool/web_fonts.py --selftest

# 本地预览构建产物（默认 http://localhost:8765）
[group('工具')]
preview port=port: build-web
    @test -d build/web || { echo "缺少 build/web，请先执行 just build-web"; exit 1; }
    @echo "预览：http://localhost:{{port}}"
    @{{python}} -m http.server {{port}} --directory build/web

# 重新生成 README 截图（docs/screenshots，离线构建以免 CDN 不可达时白屏）
[group('工具')]
shots: build-web
    @{{sh}} tool/screenshot.sh "{{port}}"

# 校验 README 截图是否齐全（CI 可用，不启动浏览器）
[group('工具')]
shots-check:
    @{{sh}} tool/screenshot.sh --check

# 清理构建产物
[group('工具')]
[confirm('确定清理 build/、.dart_tool/、coverage/ 吗？')]
clean:
    @{{flutter}} clean
    @rm -rf build .dart_tool coverage
    @echo "✓ 已清理"

# 重新下载引擎产物（Windows 报 flutter_windows.dll.pdb notFound 时用）
[group('工具')]
precache:
    @{{flutter}} precache --windows --force

# 查看可升级的依赖
[group('工具')]
outdated:
    @{{flutter}} pub outdated

# ---------------------------------------------------------------- 官网
# 本地预览官网（docs/ 目录，默认 http://localhost:8766）
[group('官网')]
site port="8766":
    @echo "官网预览：http://localhost:{{port}}/（docs/index.html）"
    @{{python}} -m http.server {{port}} --directory docs
