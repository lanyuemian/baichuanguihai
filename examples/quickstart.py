#!/usr/bin/env python3
"""
百川归海最小接入示例。

用法：
    export OPENAI_API_KEY="sk-你的密钥"
    python examples/quickstart.py
    python examples/quickstart.py --model gpt-6-luna --stream
"""

from __future__ import annotations

import argparse
import os
import sys

BASE_URL = "https://api.xhspublish.me/v1"
DEFAULT_MODEL = "deepseek-v4.1-flash"


def main() -> int:
    parser = argparse.ArgumentParser(description="百川归海接入示例")
    parser.add_argument("--model", default=DEFAULT_MODEL, help="模型名，见模型广场")
    parser.add_argument("--prompt", default="用三句话说明你是什么模型。", help="提示词")
    parser.add_argument("--stream", action="store_true", help="使用流式输出")
    parser.add_argument("--base-url", default=BASE_URL, help="网关地址")
    args = parser.parse_args()

    api_key = os.environ.get("OPENAI_API_KEY")
    if not api_key:
        print("缺少 OPENAI_API_KEY 环境变量", file=sys.stderr)
        return 2

    try:
        from openai import OpenAI
    except ImportError:
        print("请先安装依赖：pip install openai", file=sys.stderr)
        return 2

    client = OpenAI(api_key=api_key, base_url=args.base_url)

    # 先确认 Key 能看到哪些模型
    models = [m.id for m in client.models.list().data]
    if args.model not in models:
        print(f"警告：{args.model} 不在当前 Key 的模型列表里", file=sys.stderr)
        print(f"可用模型（前 10 个）：{', '.join(models[:10])}", file=sys.stderr)

    kwargs = dict(
        model=args.model,
        messages=[{"role": "user", "content": args.prompt}],
    )

    if args.stream:
        kwargs["stream"] = True
        print("--- 流式输出 ---")
        for chunk in client.chat.completions.create(**kwargs):
            if not chunk.choices:
                continue
            delta = chunk.choices[0].delta.content
            if delta:
                print(delta, end="", flush=True)
        print()
    else:
        resp = client.chat.completions.create(**kwargs)
        print("--- 回答 ---")
        print(resp.choices[0].message.content)
        if resp.usage:
            print("\n--- 用量 ---")
            print(f"输入 {resp.usage.prompt_tokens} / 输出 {resp.usage.completion_tokens}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
