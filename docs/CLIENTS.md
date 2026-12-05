# 客户端接入

> 通用规则只有两条：`base_url = https://api.xhspublish.me/v1`，`api_key = sk-你的密钥`。
> Anthropic 协议例外：`base_url` 只到域名 `https://api.xhspublish.me`，不带 `/v1`。

---

## 1. 官方 SDK

### OpenAI Python

```python
from openai import OpenAI

client = OpenAI(
    api_key="sk-你的密钥",
    base_url="https://api.xhspublish.me/v1",
)
```

### OpenAI Node

```javascript
import OpenAI from "openai";
const client = new OpenAI({
  apiKey: process.env.OPENAI_API_KEY,
  baseURL: "https://api.xhspublish.me/v1",
});
```

### Anthropic Python

```python
from anthropic import Anthropic

client = Anthropic(
    api_key="sk-你的密钥",
    base_url="https://api.xhspublish.me",
)
```

### Anthropic Node

```javascript
import Anthropic from "@anthropic-ai/sdk";
const client = new Anthropic({
  apiKey: process.env.ANTHROPIC_API_KEY,
  baseURL: "https://api.xhspublish.me",
});
```

### LangChain

```python
from langchain_openai import ChatOpenAI

llm = ChatOpenAI(
    model="deepseek-v4.1-flash",
    api_key="sk-你的密钥",
    base_url="https://api.xhspublish.me/v1",
)
```

### LlamaIndex

```python
from llama_index.llms.openai_like import OpenAILike

llm = OpenAILike(
    model="deepseek-v4.1-flash",
    api_base="https://api.xhspublish.me/v1",
    api_key="sk-你的密钥",
    is_chat_model=True,
)
```

---

## 2. 命令行助手

### Claude Code

```bash
export ANTHROPIC_BASE_URL="https://api.xhspublish.me"
export ANTHROPIC_AUTH_TOKEN="sk-你的密钥"
claude
```

PowerShell：

```powershell
$env:ANTHROPIC_BASE_URL="https://api.xhspublish.me"
$env:ANTHROPIC_AUTH_TOKEN="sk-你的密钥"
claude
```

写进 `~/.claude/settings.json` 则全局生效：

```json
{
  "env": {
    "ANTHROPIC_BASE_URL": "https://api.xhspublish.me",
    "ANTHROPIC_AUTH_TOKEN": "sk-你的密钥"
  }
}
```

### Codex CLI

`~/.codex/config.toml`：

```toml
model = "gpt-6-luna"
model_provider = "baichuan"

[model_providers.baichuan]
name = "Baichuan Guihai"
base_url = "https://api.xhspublish.me/v1"
env_key = "BAICHUAN_API_KEY"
wire_api = "responses"
```

```bash
export BAICHUAN_API_KEY="sk-你的密钥"
codex
```

要切回 DeepSeek 系模型只需改 `model = "deepseek-v4.1-flash"`，provider 段不动。

### Gemini CLI

```bash
export GEMINI_API_BASE_URL="https://api.xhspublish.me"
export GEMINI_API_KEY="sk-你的密钥"
```

Gemini 原生 SDK 的 Key 也可以走 `x-goog-api-key` 头。

---

## 3. 桌面与 GUI 客户端

### Cherry Studio

设置 → 模型服务 → 添加提供商：
- 类型：OpenAI
- API 地址：`https://api.xhspublish.me/v1`
- API 密钥：`sk-你的密钥`
- 模型：手动添加，填广场里的模型名

### Chatbox

设置 → 模型 → OpenAI API：
- API Host：`https://api.xhspublish.me`
- API Path：`/v1/chat/completions`
- API Key：`sk-你的密钥`

### CC Switch

本站支持 CC Switch 的导入格式，控制台 Key 页面直接生成配置，粘贴导入即可，不用手填。

### Dify / FastGPT / One API 类

在这些平台里新增「OpenAI 兼容」渠道：
- Base URL：`https://api.xhspublish.me/v1`
- Key：`sk-你的密钥`
- 模型名：与广场一致

---

## 4. 常见配置错误

| 现象 | 原因 | 修复 |
|---|---|---|
| `INVALID_API_KEY` | Key 拼错、被停用、或没绑分组 | 控制台确认 Key 状态与分组 |
| `API_KEY_REQUIRED` | 头名写错，比如 `Authorization: sk-xxx` 少了 `Bearer ` | 补 `Bearer ` 前缀 |
| 400 `model_not_found` | 模型名不在 Key 所属分组里 | 查 `/v1/models` 拿准确名字 |
| Anthropic 客户端报 404 | base_url 写成了 `.../v1` | Anthropic 只到域名 |
| OpenAI 客户端报 404 | base_url 少了 `/v1` | OpenAI 要带 `/v1` |
| 流式卡住不结束 | 客户端没处理 `[DONE]` 标记 | 按 SSE 逐行解析，遇 `[DONE]` 收尾 |
| 图片请求 404 | 用了自定义分组 Key 调图像接口 | 用绑定了「生图」分组的 Key |
| 429 | 触发限流或上游配额 | 读 `x-ratelimit-reset` 退避 |

---

## 5. 多客户端共用一个 Key

一个 Key 可以被多个客户端同时使用，余额与用量合并计算。要区分消耗来源时，在控制台建多个 Key 并按客户端命名（例如 `claude-code`、`chatbox`、`prod-api`），用量页就能按 Key 拆开看。

要给不同客户端不同模型权限，就分别绑不同分组：例如给生产 API 的 Key 只绑「平台推荐」，给个人实验的 Key 绑「破甲」。
