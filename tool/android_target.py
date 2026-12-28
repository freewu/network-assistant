"""从 flutter 的输出里挑出要用的 Android 目标，供 justfile 使用。

用法::

    flutter devices --machine | python tool/android_target.py device
    flutter emulators         | python tool/android_target.py emulator

输出目标的 id（最后一行），没有可用目标时输出空行并返回退出码 1。
`--selftest` 跑一组内置断言，供 `just check` 调用。
"""

import json
import sys


def _force_utf8_stdio() -> None:
    """统一 stdio 为 UTF-8。

    Windows 下 python 默认按 GBK 解码管道输入，而 flutter 的输出是 UTF-8，
    `•`（e2 80 a2）会被解成乱码导致按分隔符解析失败；输出侧同理，
    控制台 GBK 打中文 / ✓ 会 UnicodeEncodeError。
    """
    for stream in (sys.stdin, sys.stdout, sys.stderr):
        try:
            stream.reconfigure(  # type: ignore[attr-defined]
                encoding="utf-8", errors="replace"
            )
        except (AttributeError, ValueError):
            pass


def pick_device(text: str) -> str:
    """从 `flutter devices --machine` 的 JSON 里取第一个 Android 设备 id。"""
    start = text.find("[")
    if start < 0:
        return ""
    try:
        devices = json.loads(text[start:])
    except json.JSONDecodeError:
        return ""
    for device in devices:
        platform = str(device.get("targetPlatform", ""))
        if platform.startswith("android"):
            return str(device.get("id", ""))
    return ""


def pick_emulator(text: str) -> str:
    """从 `flutter emulators` 的表格里取第一个 Android AVD 的 id。

    每行形如 ``network_assistant_api36 • free clac api36 • Google • android``。
    """
    for line in text.splitlines():
        if "•" not in line:
            continue
        parts = [part.strip() for part in line.split("•")]
        if len(parts) >= 2 and parts[-1].lower().endswith("android"):
            return parts[0]
    return ""


def selftest() -> int:
    """跑一组内置断言，避免解析逻辑改动后静默失效。"""
    devices = (
        "Flutter assets will be downloaded\n"
        '[{"id": "emulator-5554", "targetPlatform": "android-x64"},'
        ' {"id": "windows", "targetPlatform": "windows-x64"}]'
    )
    assert pick_device(devices) == "emulator-5554"
    assert pick_device('[{"id": "windows", "targetPlatform": "windows-x64"}]') == ""
    assert pick_device("") == ""
    assert pick_device("not json") == ""

    emulators = (
        "1 available emulator:\n\n"
        "Id              • Name            • Manufacturer • Platform\n\n"
        "network_assistant_api36 • free clac api36 • Google       • android\n"
    )
    assert pick_emulator(emulators) == "network_assistant_api36"
    assert pick_emulator("No emulators available") == ""
    assert pick_emulator("pixel • Pixel 7 • Google • android\n") == "pixel"
    print("✓ android_target 自检通过")
    return 0


def main(argv: list[str]) -> int:
    mode = argv[1] if len(argv) > 1 else "device"
    if mode in ("--selftest", "device", "emulator"):
        _force_utf8_stdio()
    if mode == "--selftest":
        return selftest()
    text = sys.stdin.read()
    target = pick_emulator(text) if mode == "emulator" else pick_device(text)
    if not target:
        return 1
    print(target)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
