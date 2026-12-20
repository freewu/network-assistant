#!/usr/bin/env python3
"""从 IEEE OUI 标准库导出内置的 MAC 厂商数据。

用法：
    python tool/export_oui.py [输出路径]

默认从 https://standards-oui.ieee.org/ 下载四份注册表 CSV：
    oui/oui.csv      MA-L（24 位 OUI）
    oui28/mam.csv    MA-M（28 位）
    oui36/oui36.csv  MA-S（36 位）
    iab/iab.csv      IAB

合并、按前缀排序后写入 gzip 压缩的 TSV：
    assignment<TAB>registry<TAB>organization<TAB>address
默认输出 assets/db/ieee_oui.tsv.gz，运行时离线加载，不再联网。
"""
from __future__ import annotations

import argparse
import csv
import gzip
import io
import sys
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DEFAULT_OUT = ROOT / "assets" / "db" / "ieee_oui.tsv.gz"

SOURCES = (
    "https://standards-oui.ieee.org/oui/oui.csv",
    "https://standards-oui.ieee.org/oui28/mam.csv",
    "https://standards-oui.ieee.org/oui36/oui36.csv",
    "https://standards-oui.ieee.org/iab/iab.csv",
)


def _clean(value: str | None) -> str:
    """去掉制表符 / 换行并把连续空白压成一个空格。"""
    return " ".join((value or "").split())


def fetch(url: str) -> str:
    request = urllib.request.Request(
        url, headers={"User-Agent": "network-assistant-oui-export/1.0"}
    )
    with urllib.request.urlopen(request, timeout=120) as response:
        return response.read().decode("utf-8-sig")


def parse_csv(text: str) -> list[tuple[str, str, str, str]]:
    rows: list[tuple[str, str, str, str]] = []
    reader = csv.DictReader(io.StringIO(text))
    for row in reader:
        assignment = _clean(row.get("Assignment")).upper()
        registry = _clean(row.get("Registry"))
        organization = _clean(row.get("Organization Name"))
        address = _clean(row.get("Organization Address"))
        if not assignment or not registry or not organization:
            continue
        if len(assignment) not in (6, 7, 9):
            raise ValueError(f"前缀长度异常：{registry} / {assignment}")
        int(assignment, 16)
        rows.append((assignment, registry, organization, address))
    return rows


def build() -> bytes:
    rows: list[tuple[str, str, str, str]] = []
    for url in SOURCES:
        rows.extend(parse_csv(fetch(url)))
    rows.sort(key=lambda row: (row[0], row[1], row[2], row[3]))

    # 每行固定四列，字段里的制表符 / 换行已清洗；'\n' 与 gzip mtime 固定，
    # 同样数据重复导出得到相同文件，避免无意义的二进制 diff。
    text = "".join(f"{a}\t{r}\t{o}\t{addr}\n" for a, r, o, addr in rows)
    return gzip.compress(text.encode("utf-8"), compresslevel=9, mtime=0)


def main() -> None:
    for stream in (sys.stdout, sys.stderr):
        reconfigure = getattr(stream, "reconfigure", None)
        if reconfigure is not None:
            reconfigure(encoding="utf-8", errors="replace")

    parser = argparse.ArgumentParser(description="导出 IEEE OUI 厂商数据")
    parser.add_argument("output", nargs="?", type=Path, default=DEFAULT_OUT)
    args = parser.parse_args()

    data = build()
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_bytes(data)
    print(f"✓ 已写入 {args.output}（{len(data)} 字节）")


if __name__ == "__main__":
    main()
