#!/bin/sh
# Android 构建前补齐 JAVA_HOME / ANDROID_HOME。
#
# 背景：用 setx / 系统属性写入的用户变量，对「已经打开的终端」不生效；
# 从 WSL 调用 Windows 侧 flutter 时，这些变量也不会自动跨界。
#
# 约定：脚本里不写死任何系统工具链（JDK / Android SDK / AVD）的绝对路径。
# 所有路径统一在下方「工具链路径检测」段按以下来源依次推导并导出：
#   1. Windows 注册表里的当前用户环境变量（HKCU\Environment，当前值权威来源）
#   2. 当前 shell 环境变量（校验有效性，兼容非 Windows 或未写注册表的环境）
#   3. PATH 中已配置的命令（java / adb 等）反推安装根目录
#   4. 由系统用户目录推导出的标准默认安装位置
# 探测不到就保持原样，由 justfile 打印中文安装提示。

on_windows() {
  case "$(uname -s)" in
    MINGW* | MSYS* | CYGWIN*) return 0 ;;
    *) return 1 ;;
  esac
}

is_wsl() {
  on_windows && return 1
  [ -n "${WSL_DISTRO_NAME:-}" ] || grep -qi microsoft /proc/version 2>/dev/null
}

# 支持 WSL 下传入 Windows 风格路径
path_is_dir() {
  [ -n "${1:-}" ] || return 1
  [ -d "$1" ] && return 0
  if is_wsl && command -v wslpath >/dev/null 2>&1; then
    _converted="$(wslpath -u "$1" 2>/dev/null || true)"
    [ -n "$_converted" ] && [ -d "$_converted" ]
    return
  fi
  return 1
}

path_exists() {
  [ -n "${1:-}" ] || return 1
  [ -e "$1" ] && return 0
  if is_wsl && command -v wslpath >/dev/null 2>&1; then
    _converted="$(wslpath -u "$1" 2>/dev/null || true)"
    [ -n "$_converted" ] && [ -e "$_converted" ]
    return
  fi
  return 1
}

has_java() {
  [ -n "${1:-}" ] || return 1
  path_exists "$1/bin/java" || path_exists "$1/bin/java.exe"
}

valid_sdk() {
  [ -n "${1:-}" ] || return 1
  path_is_dir "$1/platform-tools"
}

# 构建工具链里的 Gradle 是 Windows 程序，必须拿 Windows 风格路径
to_windows_path() {
  if on_windows; then
    case "$1" in
      /cygdrive/[A-Za-z]/*)
        _drive="$(printf '%s' "$1" | cut -c11 | tr 'a-z' 'A-Z')"
        _rest="${1#/cygdrive/?/}"
        printf '%s:\\%s' "$_drive" "$(printf '%s' "$_rest" | tr '/' '\\')"
        ;;
      /[A-Za-z]/*)
        _drive="$(printf '%s' "$1" | cut -c2 | tr 'a-z' 'A-Z')"
        _rest="${1#/?/}"
        printf '%s:\\%s' "$_drive" "$(printf '%s' "$_rest" | tr '/' '\\')"
        ;;
      *)
        printf '%s' "$1"
        ;;
    esac
  elif command -v wslpath >/dev/null 2>&1; then
    wslpath -w "$1"
  else
    printf '%s' "$1"
  fi
}

# Git Bash（/d/...）与 Cygwin（/cygdrive/d/...）的挂载前缀不同，
# 这里按实际存在的目录转换为当前 shell 能识别的 POSIX 路径。
to_posix_path() {
  _path="$1"
  case "$_path" in
    [A-Za-z]:[\\/]*)
      if is_wsl && command -v wslpath >/dev/null 2>&1; then
        wslpath -u "$_path"
        return 0
      fi
      _drive="$(printf '%s' "$_path" | cut -c1 | tr 'A-Z' 'a-z')"
      _rest="$(printf '%s' "$_path" | cut -c3- | tr '\\' '/')"
      for _prefix in "" "/cygdrive"; do
        if [ -d "$_prefix/$_drive$_rest" ] || [ -f "$_prefix/$_drive$_rest" ]; then
          printf '%s' "$_prefix/$_drive$_rest"
          return 0
        fi
      done
      case "$(uname -s)" in
        CYGWIN*) printf '/cygdrive/%s%s' "$_drive" "$_rest" ;;
        *) printf '/%s%s' "$_drive" "$_rest" ;;
      esac
      ;;
    *)
      printf '%s' "$_path"
      ;;
  esac
}

# 运行中的终端可能仍带着移动目录前的旧环境变量，因此优先从注册表读当前值。
# WSL 下同样通过 Windows 互操作调用 reg.exe。
# 不传 /v：Git Bash 会把 /v 当成盘符路径转换，Cygwin 下 //v 又会原样传给 reg.exe。
reg_value_from() {
  command -v reg.exe >/dev/null 2>&1 || return 1
  reg.exe query "$1" 2>/dev/null | tr -d '\r' |
    sed -n "s/^[[:space:]]*$2[[:space:]][[:space:]]*REG_[A-Z_]*[[:space:]]*//p" |
    head -n 1
}

reg_value() {
  reg_value_from 'HKCU\Environment' "$1"
}

# 从系统目录推导出的常见 JDK 安装位置
detect_jdk() {
  for _value in "$(reg_value JAVA_HOME || true)" "${JAVA_HOME:-}"; do
    if has_java "$_value"; then
      printf '%s' "$_value"
      return 0
    fi
  done

  _java_bin="$(command -v java 2>/dev/null || true)"
  case "$_java_bin" in
    */bin/java | */bin/java.exe)
      _candidate="${_java_bin%/bin/java}"
      _candidate="${_candidate%/bin/java.exe}"
      if has_java "$_candidate"; then
        to_windows_path "$_candidate"
        return 0
      fi
      ;;
  esac

  if on_windows; then
    if [ -n "${USERPROFILE:-}" ]; then
      for _dir in "$USERPROFILE"/jdks/*; do
        has_java "$_dir" && { to_windows_path "$_dir"; return 0; }
      done
    fi
    if [ -n "${LOCALAPPDATA:-}" ]; then
      for _dir in "$LOCALAPPDATA/Programs/Eclipse Adoptium"/*; do
        has_java "$_dir" && { to_windows_path "$_dir"; return 0; }
      done
    fi
    if [ -n "${PROGRAMFILES:-}" ]; then
      for _dir in \
        "$PROGRAMFILES/Android/Android Studio/jbr" \
        "$PROGRAMFILES/Java"/*; do
        has_java "$_dir" && { to_windows_path "$_dir"; return 0; }
      done
    fi
  elif is_wsl && command -v wslpath >/dev/null 2>&1; then
    _win_profile="$(reg_value_from 'HKCU\Volatile Environment' USERPROFILE || true)"
    _win_local="$(reg_value_from 'HKCU\Volatile Environment' LOCALAPPDATA || true)"
    _win_program_files="$(
      reg_value_from 'HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion' ProgramFilesDir ||
        true
    )"
    if [ -n "$_win_profile" ]; then
      _profile_dir="$(wslpath -u "$_win_profile" 2>/dev/null || true)"
      if [ -n "$_profile_dir" ]; then
        for _dir in "$_profile_dir"/jdks/*; do
          has_java "$_dir" && { to_windows_path "$_dir"; return 0; }
        done
      fi
    fi
    if [ -n "$_win_local" ]; then
      _local_dir="$(wslpath -u "$_win_local" 2>/dev/null || true)"
      if [ -n "$_local_dir" ]; then
        for _dir in "$_local_dir/Programs/Eclipse Adoptium"/*; do
          has_java "$_dir" && { to_windows_path "$_dir"; return 0; }
        done
      fi
    fi
    if [ -n "$_win_program_files" ]; then
      _program_files_dir="$(wslpath -u "$_win_program_files" 2>/dev/null || true)"
      if [ -n "$_program_files_dir" ]; then
        for _dir in \
          "$_program_files_dir/Android/Android Studio/jbr" \
          "$_program_files_dir/Java"/*; do
          has_java "$_dir" && { to_windows_path "$_dir"; return 0; }
        done
      fi
    fi
  fi
  return 1
}

# 支持通过环境变量显式指定 SDK 根目录；否则从注册表、PATH 与系统默认位置推导
detect_android_sdk() {
  for _key in ANDROID_HOME ANDROID_SDK_ROOT; do
    _value="$(reg_value "$_key" || true)"
    if valid_sdk "$_value"; then
      printf '%s' "$_value"
      return 0
    fi
  done
  for _value in "${ANDROID_HOME:-}" "${ANDROID_SDK_ROOT:-}"; do
    if valid_sdk "$_value"; then
      printf '%s' "$_value"
      return 0
    fi
  done

  _old_ifs="$IFS"
  IFS=:
  for _entry in $PATH; do
    case "$_entry" in
      */platform-tools)
        _candidate="${_entry%/platform-tools}"
        if valid_sdk "$_candidate"; then
          IFS="$_old_ifs"
          to_windows_path "$_candidate"
          return 0
        fi
        ;;
    esac
  done
  IFS="$_old_ifs"

  if on_windows; then
    if [ -n "${LOCALAPPDATA:-}" ] && valid_sdk "$LOCALAPPDATA/Android/Sdk"; then
      printf '%s' "$LOCALAPPDATA/Android/Sdk"
      return 0
    fi
  elif is_wsl && command -v wslpath >/dev/null 2>&1; then
    _win_local="$(reg_value_from 'HKCU\Volatile Environment' LOCALAPPDATA || true)"
    if [ -n "$_win_local" ]; then
      _local_dir="$(wslpath -u "$_win_local" 2>/dev/null || true)"
      if [ -n "$_local_dir" ] && valid_sdk "$_local_dir/Android/Sdk"; then
        to_windows_path "$_local_dir/Android/Sdk"
        return 0
      fi
    fi
  fi
  return 1
}

detect_android_user_home() {
  for _value in "$(reg_value ANDROID_USER_HOME || true)" "${ANDROID_USER_HOME:-}"; do
    if [ -n "$_value" ] && path_is_dir "$_value"; then
      printf '%s' "$_value"
      return 0
    fi
  done

  if on_windows; then
    if [ -n "${USERPROFILE:-}" ] && path_is_dir "$USERPROFILE/.android"; then
      printf '%s\\%s' "$USERPROFILE" '.android'
      return 0
    fi
  elif is_wsl && command -v wslpath >/dev/null 2>&1; then
    _win_profile="$(reg_value_from 'HKCU\Volatile Environment' USERPROFILE || true)"
    if [ -n "$_win_profile" ]; then
      _profile_dir="$(wslpath -u "$_win_profile" 2>/dev/null || true)"
      if [ -n "$_profile_dir" ] && [ -d "$_profile_dir/.android" ]; then
        printf '%s\\%s' "$_win_profile" '.android'
        return 0
      fi
    fi
  fi
  return 1
}

detect_android_avd_home() {
  for _value in "$(reg_value ANDROID_AVD_HOME || true)" "${ANDROID_AVD_HOME:-}"; do
    if [ -n "$_value" ] && path_is_dir "$_value"; then
      printf '%s' "$_value"
      return 0
    fi
  done

  if [ -n "${current_user_home:-}" ] && path_is_dir "$current_user_home/avd"; then
    printf '%s' "$current_user_home/avd"
    return 0
  fi

  if on_windows; then
    if [ -n "${USERPROFILE:-}" ] && path_is_dir "$USERPROFILE/.android/avd"; then
      printf '%s\\%s' "$USERPROFILE" '.android/avd'
      return 0
    fi
  elif is_wsl && command -v wslpath >/dev/null 2>&1; then
    _win_profile="$(reg_value_from 'HKCU\Volatile Environment' USERPROFILE || true)"
    if [ -n "$_win_profile" ]; then
      _profile_dir="$(wslpath -u "$_win_profile" 2>/dev/null || true)"
      if [ -n "$_profile_dir" ] && [ -d "$_profile_dir/.android/avd" ]; then
        printf '%s\\%s' "$_win_profile" '.android/avd'
        return 0
      fi
    fi
  fi
  return 1
}

# ------------------------------------------------------------ 工具链路径检测
# 头部统一检测并导出，后续只使用这些变量，不再写死具体盘符路径。

detected="$(detect_jdk || true)"
[ -n "$detected" ] && JAVA_HOME="$detected"
if [ -n "${JAVA_HOME:-}" ]; then
  export JAVA_HOME
fi

current_sdk="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-}}"
detected="$(detect_android_sdk || true)"
[ -n "$detected" ] && current_sdk="$detected"
if [ -n "$current_sdk" ]; then
  ANDROID_HOME="$current_sdk"
  ANDROID_SDK_ROOT="$current_sdk"
  export ANDROID_HOME ANDROID_SDK_ROOT
fi

current_user_home="${ANDROID_USER_HOME:-}"
detected="$(detect_android_user_home || true)"
[ -n "$detected" ] && current_user_home="$detected"
if [ -n "$current_user_home" ]; then
  export ANDROID_USER_HOME="$current_user_home"
fi

current_avd_home="${ANDROID_AVD_HOME:-}"
detected="$(detect_android_avd_home || true)"
[ -n "$detected" ] && current_avd_home="$detected"
if [ -n "$current_avd_home" ]; then
  export ANDROID_AVD_HOME="$current_avd_home"
fi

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
if is_wsl; then
  WSLENV="JAVA_HOME:ANDROID_HOME:ANDROID_SDK_ROOT:ANDROID_USER_HOME:ANDROID_AVD_HOME:${WSLENV:-}"
  export WSLENV
fi
