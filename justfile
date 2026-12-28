# network-assistant —— Flutter 网工助手（命令速查 + 子网 / VLAN / 路由 / 带宽工具集）
#
#   常用：just test · just analyze · just run · just build-windows
#   列表：直接执行 just（不带参数）
#   说明：在 WSL 中会自动通过 cmd.exe 调用 Windows 侧的 flutter / dart

set shell := ["bash", "-uc"]
# Windows 上用 Git Bash 的 sh（勿用 bash：PATH 里的 bash.exe 通常是 WSL 的，
# 那样会以 Linux 路径执行 flutter 的 shell 脚本而报 $'\r' 错误）
set windows-shell := ["sh", "-uc"]

# 项目根目录
root := justfile_directory()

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
  '_fl() { WSLENV="JAVA_HOME:ANDROID_HOME:ANDROID_SDK_ROOT:ANDROID_USER_HOME:ANDROID_AVD_HOME:${WSLENV:-}" cmd.exe /c "cd /d $(wslpath -w "$PWD") && flutter $*"; }; _fl'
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

# 运行应用，可附加参数：just run -d windows
[group('开发')]
run *args:
    @{{flutter}} run {{args}}

# 在当前桌面平台启动开发调试（Windows → windows，macOS → macos）
[group('开发')]
dev:
    @if [ "{{wsl}}" = "1" ] || [ "{{os()}}" = "windows" ]; then \
      echo "  在 Windows 桌面启动调试"; \
      {{flutter}} run -d windows; \
    elif [ "{{os()}}" = "macos" ]; then \
      echo "  在 macOS 桌面启动调试"; \
      {{flutter}} run -d macos; \
    else \
      echo "✗ just dev 仅支持 Windows 与 macOS；其他平台请用 just linux / ios / android"; \
      exit 1; \
    fi

# 在 Windows 桌面上调试
[group('开发')]
windows:
    @{{flutter}} run -d windows

# 在 Linux 桌面上调试
[group('开发')]
linux:
    @{{flutter}} run -d linux

# 在 macOS 桌面上调试
[group('开发')]
macos:
    @{{flutter}} run -d macos

# 在 iOS 设备 / 模拟器上调试
[group('开发')]
ios:
    @{{flutter}} run -d ios

# 在 Android 设备 / 模拟器上调试（自动选中第一个 Android 目标）
[group('开发')]
android:
    @. tool/android-env.sh; \
      id=$({{flutter}} devices --machine | {{python}} tool/android_target.py device); \
      [ -n "$id" ] || { \
        echo "✗ 没有检测到 Android 设备或模拟器。"; \
        echo "  · 真机：打开「开发者选项 → USB 调试」，USB 模式选「传输文件」，并在手机上允许本机调试"; \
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
    @. tool/android-env.sh; {{flutter}} devices

# 查看环境诊断
[group('开发')]
doctor:
    @. tool/android-env.sh; {{flutter}} doctor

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

# 命令速查数据、文案与命令页
[group('质量')]
test-commands:
    @{{flutter}} test test/commands_test.dart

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

# 构建 Linux 桌面版
[group('构建')]
build-linux:
    @{{flutter}} build linux --release

# 构建 macOS 桌面版
[group('构建')]
build-macos:
    @{{flutter}} build macos --release

# 构建 iOS（未签名）
[group('构建')]
build-ios:
    @{{flutter}} build ios --release --no-codesign

# 提示五个发布平台的构建命令
[group('构建')]
build:
    @echo "按所在平台分别执行：just build-windows / build-linux / build-macos / build-ios / build-apk"

# CI 流水线：依赖 → 检查 → 构建 Android APK
[group('构建')]
ci: deps check build-apk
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
