#!/usr/bin/env python3
"""从 develop-assistant 的 commands.db 导出网工助手内置的网络命令速查 JSON。

用法：
    python tool/export_commands.py [源 commands.db] [输出 commands.json]

默认读取 ../develop-assistant/assets/db/commands.db，输出 assets/db/commands.json。
只保留网络工程相关的速查手册；对 Linux / Windows / Kubernetes / ESXi
这类综合手册只截取网络相关分组与命令。
"""
from __future__ import annotations

import json
import re
import sqlite3
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DEFAULT_SRC = ROOT.parent / "develop-assistant" / "assets" / "db" / "commands.db"
DEFAULT_OUT = ROOT / "assets" / "db" / "commands.json"

# 整部手册都与网络工程相关，完整保留。
FULL_SHEETS = {
    # 系统与 Shell
    "tc-commands",
    "linux-perf-commands",
    # 网络诊断与抓包
    "curl-commands",
    "nmap-commands",
    "tcpdump-commands",
    "wireshark-filters",
    "nc-commands",
    # 压测与性能
    "ab-commands",
    "wrk-commands",
    "wrk2-commands",
    "k6-commands",
    "vegeta-commands",
    "hey-commands",
    # 容器与 Kubernetes
    "docker-commands",
    "nerdctl-commands",
    "istioctl-commands",
    "cilium-commands",
    # Web 服务与负载均衡
    "nginx-commands",
    "openresty-commands",
    "apisix-commands",
    "traefik-commands",
    "haproxy-commands",
    "keepalived-commands",
    # 安全
    "openssl-commands",
    "certbot-commands",
    "ssh-keygen-commands",
    # 虚拟化与带外管理
    "virsh-commands",
    "xe-commands",
    "ipmitool-commands",
    "racadm-commands",
}

# 综合手册里只保留这些网络相关分组（整组保留）。
PARTIAL_GROUPS = {
    "linux-commands": {"网络排查", "防火墙与安全"},
    "windows-cmd-commands": {"网络诊断"},
    "k8s-commands": {"Service 与 Ingress"},
    "esxcli-commands": {
        "网络 vSwitch 与端口组",
        "VMkernel 与路由 DNS",
        "防火墙与网络诊断",
    },
}

# 综合手册其他分组里，按命令文本补充保留的网络相关命令。
EXTRA_TERMS = {
    "linux-commands": (
        r"\b(?:iptables|ip6tables|nft|ufw|firewall-cmd|firewalld|sshd?|ssh-keygen|"
        r"dig|nslookup|ping|traceroute|tracepath|mtr|curl|wget|nc|netcat|socat|"
        r"tcpdump|tshark|ethtool|nmcli|ip|ss|netstat|arp|route)\b|"
        r"ssh|防火墙|网卡|网络|端口|域名解析|监听端口"
    ),
    "windows-cmd-commands": (
        r"\b(?:netsh|ping|tracert|pathping|nslookup|ipconfig|telnet|ssh|scp|"
        r"certutil|firewall|route|arp|netstat|nbtstat|bitsadmin)\b|"
        r"网络|防火墙|端口|DNS|代理|网卡"
    ),
    "k8s-commands": (
        r"\b(?:curl|wget|resolv\.conf|port-forward|podIP|podIPs|hostIP|hostNetwork|"
        r"hostPort|nodePort|ClusterIP|LoadBalancer|endpoint|endpointslices?|"
        r"networkpolicy|ingress|service|svc|kube-proxy|coredns|calico|cilium|"
        r"network|dns|netshoot|nc|dig|nslookup)\b|"
        r"网络|端口转发|服务发现|域名解析|地址"
    ),
    "esxcli-commands": (
        r"\b(?:esxcli\s+network|vswitch|portgroup|vmk|vmkernel|firewall|dns|route)\b|"
        r"网络|vSwitch|端口组|路由"
    ),
}

def export(src: Path, out: Path) -> None:
    db = sqlite3.connect(f"file:{src}?mode=ro", uri=True)
    db.row_factory = sqlite3.Row
    categories = db.execute(
        "SELECT id, key, name, description, position FROM category ORDER BY position"
    ).fetchall()

    result = {
        "meta": {},
        "categories": [],
        "sheets": [],
    }
    total_commands = 0
    total_sheets = 0
    for cat in categories:
        sheets = db.execute(
            "SELECT * FROM cheatsheet WHERE category_id = ? ORDER BY position",
            (cat["id"],),
        ).fetchall()
        cat_sheets = []
        for sheet in sheets:
            slug = sheet["slug"]
            if slug not in FULL_SHEETS and slug not in PARTIAL_GROUPS:
                continue
            full = slug in FULL_SHEETS
            groups = []
            group_rows = db.execute(
                "SELECT id, name, emoji, position FROM command_group "
                "WHERE cheatsheet_id = ? ORDER BY position",
                (sheet["id"],),
            ).fetchall()
            extra_rx = re.compile(EXTRA_TERMS.get(slug, r"$^"), re.IGNORECASE)
            for group in group_rows:
                keep_group = full or group["name"] in PARTIAL_GROUPS[slug]
                cmd_rows = db.execute(
                    "SELECT id, command, description, position FROM command "
                    "WHERE group_id = ? ORDER BY position",
                    (group["id"],),
                ).fetchall()
                if not keep_group:
                    cmd_rows = [
                        row
                        for row in cmd_rows
                        if extra_rx.search(f"{row['command']} {row['description'] or ''}")
                    ]
                if not cmd_rows:
                    continue
                groups.append(
                    {
                        "id": group["id"],
                        "name": group["name"],
                        "emoji": group["emoji"] or "",
                        "commands": [
                            {
                                "id": row["id"],
                                "command": row["command"],
                                "description": row["description"] or "",
                            }
                            for row in cmd_rows
                        ],
                    }
                )
            if not groups:
                continue
            command_count = sum(len(g["commands"]) for g in groups)
            total_commands += command_count
            total_sheets += 1
            recipes = []
            faqs = []
            if full:
                recipes = [
                    {"name": r["name"], "command": r["command"]}
                    for r in db.execute(
                        "SELECT name, command FROM recipe WHERE cheatsheet_id = ? "
                        "ORDER BY position",
                        (sheet["id"],),
                    )
                ]
                faqs = [
                    {
                        "question": r["question"],
                        "answer": r["answer"] or "",
                    }
                    for r in db.execute(
                        "SELECT question, answer FROM faq WHERE cheatsheet_id = ? "
                        "ORDER BY position",
                        (sheet["id"],),
                    )
                ]
            highlights = [
                r["text"]
                for r in db.execute(
                    "SELECT text FROM highlight WHERE cheatsheet_id = ? "
                    "ORDER BY position",
                    (sheet["id"],),
                )
            ]
            cat_sheets.append(
                {
                    "id": sheet["id"],
                    "slug": slug,
                    "url": sheet["url"],
                    "name": sheet["name"],
                    "tagline": sheet["tagline"] or "",
                    "summary": sheet["summary"] or "",
                    "icon": sheet["icon"] or "",
                    "categoryKey": cat["key"],
                    "categoryName": cat["name"],
                    "commandCount": command_count,
                    "groupCount": len(groups),
                    "about": sheet["about"] or "",
                    "updated": sheet["updated"] or "",
                    "highlights": highlights,
                    "groups": groups,
                    "recipes": recipes,
                    "faqs": faqs,
                }
            )
        if not cat_sheets:
            continue
        result["categories"].append(
            {
                "key": cat["key"],
                "name": cat["name"],
                "description": cat["description"] or "",
            }
        )
        result["sheets"].extend(cat_sheets)

    meta = dict(db.execute("SELECT key, value FROM meta").fetchall())
    result["meta"] = {
        "source": meta.get("source", "https://tool.geek.cab/category/cheatsheet"),
        "generatedAt": meta.get("generated_at", ""),
        "totalCommands": total_commands,
        "totalSheets": total_sheets,
    }
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(
        json.dumps(result, ensure_ascii=False, separators=(",", ":")),
        encoding="utf-8",
    )
    print(
        f"✓ 已导出 {total_sheets} 部手册 / {total_commands} 条命令 / "
        f"{len(result['categories'])} 个分类 → {out.relative_to(ROOT)} "
        f"({out.stat().st_size / 1024:.0f} KB)"
    )


if __name__ == "__main__":
    src = Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else DEFAULT_SRC
    out = Path(sys.argv[2]).resolve() if len(sys.argv) > 2 else DEFAULT_OUT
    export(src, out)
