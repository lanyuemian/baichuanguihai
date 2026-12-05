#!/usr/bin/env bash
# 百川归海最小接入示例（curl）
#
# 用法：
#   export OPENAI_API_KEY="sk-你的密钥"
#   bash examples/curl.sh            # 非流式
#   bash examples/curl.sh --stream   # 流式

set -euo pipefail

BASE_URL="${BASE_URL:-https://api.xhspublish.me/v1}"
MODEL="${MODEL:-deepseek-v4.1-flash}"
: "${OPENAI_API_KEY:?缺少 OPENAI_API_KEY 环境变量}"

if [[ "${1:-}" == "--stream" ]]; then
  echo "--- 流式输出 ---"
  curl -sN "$BASE_URL/chat/completions" \
    -H "Authorization: Bearer $OPENAI_API_KEY" \
    -H "Content-Type: application/json" \
    -d "{\"model\":\"$MODEL\",\"stream\":true,\"messages\":[{\"role\":\"user\",\"content\":\"数到五\"}]}"
  exit 0
fi

echo "--- 可用模型（前 10 个）---"
curl -s "$BASE_URL/models" \
  -H "Authorization: Bearer $OPENAI_API_KEY" |
  python -c "import sys,json;d=json.load(sys.stdin)['data'];print(', '.join(m['id'] for m in d[:10]))"

echo
echo "--- 对话 ---"
curl -s "$BASE_URL/chat/completions" \
  -H "Authorization: Bearer $OPENAI_API_KEY" \
  -H "Content-Type: application/json" \
  -d "{\"model\":\"$MODEL\",\"messages\":[{\"role\":\"user\",\"content\":\"用三句话说明你是什么模型。\"}]}" |
  python -c "import sys,json;d=json.load(sys.stdin);print(d['choices'][0]['message']['content']);u=d.get('usage') or {};print('\n输入',u.get('prompt_tokens'),'/ 输出',u.get('completion_tokens'))"
