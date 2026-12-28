#!/bin/sh
# Android 构建前补齐 JAVA_HOME / ANDROID_HOME。
#
# 背景：用 setx / 系统属性写入的用户变量，对「已经打开的终端」不生效；
# 从 WSL 调用 Windows 侧 flutter 时，这些变量也不会自动跨界。
# 这里做一次探测：探测不到就保持原样，由 justfile 打印中文安装提示。

on_windows() {
  case "$(uname -s)" in
    MINGW* | MSYS* | CYGWIN*) return 0 ;;
    *) return 1 ;;
  esac
}

has_java() {
  [ -n "${1:-}" ] || return 1
  [ -x "$1/bin/java" ] || [ -f "$1/bin/java.exe" ]
}

# 构建工具链里的 Gradle 是 Windows 程序，必须拿 Windows 风格路径
to_windows_path() {
  if on_windows; then
    printf '%s' "$1"
  elif command -v wslpath >/dev/null 2>&1; then
    wslpath -w "$1"
  else
    printf '%s' "$1"
  fi
}

# Git Bash（/d/...）与 Cygwin（/cygdrive/d/...）的挂载前缀不同，
# 这里按实际存在的目录转换为当前 shell 能识别的 POSIX 路径。
to_posix_path() {
  path="$1"
  case "$path" in
    [A-Za-z]:[\\/]*)
      drive="$(printf '%s' "$path" | cut -c1 | tr 'A-Z' 'a-z')"
      rest="$(printf '%s' "$path" | cut -c3- | tr '\\' '/')"
      for prefix in "" "/cygdrive"; do
        if [ -d "$prefix/$drive$rest" ] || [ -f "$prefix/$drive$rest" ]; then
          printf '%s' "$prefix/$drive$rest"
          return 0
        fi
      done
      case "$(uname -s)" in
        CYGWIN*) printf '/cygdrive/%s%s' "$drive" "$rest" ;;
        *) printf '/%s%s' "$drive" "$rest" ;;
      esac
      ;;
    *) printf '%s' "$path" ;;
  esac
}

# 运行中的终端可能仍带着移动目录前的旧环境变量，因此优先从注册表读当前值。
# 不传 /v：Git Bash 会把 /v 当成盘符路径转换，Cygwin 下 //v 又会原样传给 reg.exe。
reg_value() {
  on_windows || return 1
  reg.exe query 'HKCU\Environment' 2>/dev/null | tr -d '\r' |
    sed -n "s/^[[:space:]]*$1[[:space:]][[:space:]]*REG_SZ[[:space:]]*//p"
}

valid_sdk() {
  [ -n "${1:-}" ] || return 1
  [ -d "$1/platform-tools" ]
}

# 按「本项目文档推荐的安装位置」依次查找 JDK
detect_jdk() {
  if on_windows; then
    for dir in \
      "$USERPROFILE"/jdks/* \
      "$LOCALAPPDATA"/Programs/Eclipse\ Adoptium/* \
      "$PROGRAMFILES"/Android/Android\ Studio/jbr \
      "$PROGRAMFILES"/Java/*; do
      has_java "$dir" && { to_windows_path "$dir"; return 0; }
    done
  else
    for dir in \
      /mnt/c/Users/*/jdks/* \
      "/mnt/c/Program Files/Android/Android Studio/jbr"; do
      has_java "$dir" && { to_windows_path "$dir"; return 0; }
    done
  fi
  return 1
}

if ! has_java "${JAVA_HOME:-}"; then
  detected="$(detect_jdk)" || detected=""
  [ -n "$detected" ] && JAVA_HOME="$detected"
fi
[ -n "${JAVA_HOME:-}" ] && export JAVA_HOME

current_sdk="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-}}"
if ! valid_sdk "$current_sdk"; then
  detected=""
  if on_windows; then
    for key in ANDROID_HOME ANDROID_SDK_ROOT; do
      value="$(reg_value "$key")"
      if valid_sdk "$value"; then
        detected="$value"
        break
      fi
    done
    if [ -z "$detected" ]; then
      for candidate in "$LOCALAPPDATA/Android/Sdk" 'D:\env\Android\Sdk'; do
        valid_sdk "$candidate" && { detected="$candidate"; break; }
      done
    fi
  fi
  if [ -z "$detected" ]; then
    for sdk in \
      /mnt/d/env/Android/Sdk \
      /mnt/c/Users/*/AppData/Local/Android/Sdk; do
      [ -d "$sdk/platform-tools" ] && { detected="$(to_windows_path "$sdk")"; break; }
    done
  fi
  [ -n "$detected" ] && current_sdk="$detected"
fi
[ -n "$current_sdk" ] && ANDROID_HOME="$current_sdk"
[ -n "${ANDROID_HOME:-}" ] && export ANDROID_HOME
[ -n "${ANDROID_HOME:-}" ] && export ANDROID_SDK_ROOT="$ANDROID_HOME"

# AVD / adbkey 目录也可能已迁走，补齐移动后的用户目录与 AVD 目录
current_user_home="${ANDROID_USER_HOME:-}"
if [ -z "$current_user_home" ] || [ ! -d "$current_user_home" ]; then
  value="$(reg_value ANDROID_USER_HOME)"
  [ -n "$value" ] && [ -d "$value" ] && current_user_home="$value"
fi
if [ -z "$current_user_home" ]; then
  for candidate in 'D:\.android' /mnt/d/env/.android; do
    if [ -d "$candidate" ]; then
      on_windows || candidate="$(to_windows_path "$candidate")"
      current_user_home="$candidate"
      break
    fi
  done
fi
[ -n "$current_user_home" ] && export ANDROID_USER_HOME="$current_user_home"

current_avd_home="${ANDROID_AVD_HOME:-}"
if [ -z "$current_avd_home" ] || [ ! -d "$current_avd_home" ]; then
  value="$(reg_value ANDROID_AVD_HOME)"
  [ -n "$value" ] && [ -d "$value" ] && current_avd_home="$value"
fi
if [ -z "$current_avd_home" ] && [ -n "$current_user_home" ]; then
  [ -d "$current_user_home/avd" ] && current_avd_home="$current_user_home/avd"
fi
if [ -z "$current_avd_home" ]; then
  for candidate in 'D:\.android\avd' /mnt/d/env/.android/avd; do
    if [ -d "$candidate" ]; then
      on_windows || candidate="$(to_windows_path "$candidate")"
      current_avd_home="$candidate"
      break
    fi
  done
fi
[ -n "$current_avd_home" ] && export ANDROID_AVD_HOME="$current_avd_home"

# 让 adb / emulator / sdkmanager 直接可用（WSL 里这些是 Windows 程序，不掺和 PATH）
if on_windows && [ -n "${ANDROID_HOME:-}" ]; then
  android_home_posix="$(to_posix_path "$ANDROID_HOME")"
  for dir in \
    "$android_home_posix/platform-tools" \
    "$android_home_posix/emulator" \
    "$android_home_posix/cmdline-tools/latest/bin"; do
    case ":$PATH:" in
      *":$dir:"*) ;;
      *) PATH="$dir:$PATH" ;;
    esac
  done
  export PATH
fi

# WSL 里仅 export 不会传给 cmd.exe，要用 WSLENV 声明共享哪些变量
if ! on_windows && [ -n "${WSL_DISTRO_NAME:-}" ]; then
  WSLENV="JAVA_HOME:ANDROID_HOME:ANDROID_SDK_ROOT:ANDROID_USER_HOME:ANDROID_AVD_HOME:${WSLENV:-}"
  export WSLENV
fi
