#!/usr/bin/env python3
"""把模型广场快照 JSON 汇总成 data/SUMMARY.md。"""

from __future__ import annotations

import json
import sys
import pathlib
from datetime import datetime


def main() -> int:
    if len(sys.argv) < 2:
        print("用法: summarize.py <snapshot.json> [out.md]", file=sys.stderr)
        return 2

    src = pathlib.Path(sys.argv[1])
    out = pathlib.Path(sys.argv[2]) if len(sys.argv) > 2 else pathlib.Path("data/SUMMARY.md")

    data = json.loads(src.read_text(encoding="utf-8"))["data"]
    groups = data["groups"]

    models: dict[str, dict] = {}
    for g in groups:
        for m in g["models"]:
            models.setdefault(m["name"], m)

    token = [m for m in models.values() if m["pricing"]["billing_mode"] == "token"]
    image = [m for m in models.values() if m["pricing"]["billing_mode"] == "image"]

    lines = [
        "# 模型快照",
        "",
        f"来源：`{src.name}`",
        f"生成时间：{datetime.now().strftime('%Y-%m-%d %H:%M:%S')}",
        "",
        "## 概览",
        "",
        "| 指标 | 数值 |",
        "|---|---:|",
        f"| 分组数 | {len(groups)} |",
        f"| 唯一模型数 | {len(models)} |",
        f"| 文本模型 | {len(token)} |",
        f"| 生图模型 | {len(image)} |",
        "",
        "## 分组",
        "",
        "| 分组 | 模型数 | 倍率 |",
        "|---|---:|---:|",
    ]
    for g in groups:
        lines.append(f"| {g['name']} | {len(g['models'])} | {g['rate_multiplier']} |")

    lines += [
        "",
        "## 文本模型（USD / 1M tokens，按输入价升序）",
        "",
        "| 模型 | 厂商 | 输入 | 输出 | 缓存读 |",
        "|---|---|---:|---:|---:|",
    ]
    for m in sorted(token, key=lambda x: x["pricing"]["input_price"]):
        p = m["pricing"]
        lines.append(
            "| {name} | {vendor} | {i:.4f} | {o:.4f} | {c:.4f} |".format(
                name=m["name"],
                vendor=m["vendor"],
                i=p["input_price"] * 1e6,
                o=p["output_price"] * 1e6,
                c=p["cache_read_price"] * 1e6,
            )
        )

    lines += [
        "",
        "## 生图模型（USD / 张）",
        "",
        "| 模型 | 单价 |",
        "|---|---:|",
    ]
    for m in sorted(image, key=lambda x: x["pricing"]["per_request_price"] or 0):
        lines.append(f"| {m['name']} | {m['pricing']['per_request_price']} |")

    text = "\n".join(lines) + "\n"
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(text, encoding="utf-8")
    print(text)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
