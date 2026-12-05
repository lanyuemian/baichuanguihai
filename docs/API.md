# 接口参考

> 基址：`https://api.xhspublish.me/v1`
> 直连源站：`https://origin.xhspublish.me/v1`（不走 CDN，适合可直连网络，不自动故障转移）
> 协议：OpenAI 兼容。Anthropic Messages 与 Responses API 同时可用。

---

## 1. 鉴权

三种请求头任选其一，值都是控制台创建的 API Key：

| 头 | 典型客户端 |
|---|---|
| `Authorization: Bearer sk-xxxx` | OpenAI SDK、curl、绝大多数框架 |
| `x-api-key: sk-xxxx` | Anthropic SDK / Claude Code |
| `x-goog-api-key: sk-xxxx` | Gemini 原生 SDK |

缺头返回：

```json
{"code":"API_KEY_REQUIRED","message":"API key is required in Authorization header (Bearer scheme), x-api-key header, or x-goog-api-key header"}
```

Key 无效或未绑定分组返回：

```json
{"code":"INVALID_API_KEY","message":"Invalid API key"}
```

Key 必须绑定至少一个分组，分组的模型集合决定这个 Key 能调哪些 `model`。

---

## 2. 路由清单

| 方法 | 路径 | 说明 |
|---|---|---|
| POST | `/v1/chat/completions` | 对话补全，支持 `stream: true` 走 SSE |
| POST | `/v1/responses` | OpenAI Responses API |
| POST | `/v1/responses/input_tokens` | 输入 token 预估算 |
| POST | `/v1/messages` | Anthropic Messages 协议 |
| POST | `/v1/images/generations` | 文生图 |
| POST | `/v1/images/edits` | 图像编辑 |
| POST | `/v1/embeddings` | 文本向量化 |
| GET | `/v1/models` | 当前 Key 可用的模型列表 |

以下路由在本站**不提供**（探测返回 404）：`/v1/rerank`、`/v1/audio/speech`、`/v1/audio/transcriptions`、`/v1/moderations`。

探测返回 401 表示路由存在但缺 Key；返回 404 表示该路由未开放。

---

## 3. 对话补全

```bash
curl "https://api.xhspublish.me/v1/chat/completions" \
  -H "Authorization: Bearer $OPENAI_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "model": "deepseek-v4.1-flash",
    "messages": [
      {"role": "system", "content": "你是一个简洁的回答者"},
      {"role": "user", "content": "用一句话解释什么是 API 网关"}
    ],
    "temperature": 0.7,
    "stream": false
  }'
```

流式：

```bash
curl -N "https://api.xhspublish.me/v1/chat/completions" \
  -H "Authorization: Bearer $OPENAI_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"deepseek-v4.1-flash","stream":true,"messages":[{"role":"user","content":"数到 5"}]}'
```

SSE 以 `data: {...}` 分块下发，最后一块为 `data: [DONE]`。

### 视觉输入

带 `image_url` 内容块，模型需支持视觉（如 `gemini-3.8-flash`、`gpt-6-luna`、`claude-opus-5-5`）：

```json
{
  "model": "gemini-3.8-flash",
  "messages": [{
    "role": "user",
    "content": [
      {"type": "text", "text": "这张图里有什么"},
      {"type": "image_url", "image_url": {"url": "https://example.com/a.png"}}
    ]
  }]
}
```

### 函数调用

标准 OpenAI `tools` / `tool_choice` 字段原样透传，返回 `tool_calls`。

---

## 4. Anthropic Messages

给 Claude Code、Anthropic SDK 用。注意 `base_url` 只到域名，不带到 `/v1`：

```python
from anthropic import Anthropic

client = Anthropic(
    api_key="sk-你的密钥",
    base_url="https://api.xhspublish.me",
)
msg = client.messages.create(
    model="claude-haiku-5-5",
    max_tokens=256,
    messages=[{"role": "user", "content": "你好"}],
)
print(msg.content[0].text)
```

```bash
curl "https://api.xhspublish.me/v1/messages" \
  -H "x-api-key: $ANTHROPIC_AUTH_TOKEN" \
  -H "anthropic-version: 2023-06-01" \
  -H "Content-Type: application/json" \
  -d '{"model":"claude-haiku-5-5","max_tokens":64,"messages":[{"role":"user","content":"你好"}]}'
```

---

## 5. 图像生成

按张计费，支持 `gpt-image-2`、`gpt-image-2.5`、`nano-banana-pro`、`nano-banana-2.1`、`gemini-3.1-flash-image`、`doubao-seedream-5`。

```bash
curl "https://api.xhspublish.me/v1/images/generations" \
  -H "Authorization: Bearer $OPENAI_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"gpt-image-2","prompt":"五条支流汇入大海，矢量扁平，深色背景","size":"1024x1024","n":1}'
```

响应 `data[].url` 或 `data[].b64_json`，取决于模型的 `response_format` 支持情况。

---

## 6. 向量化

```bash
curl "https://api.xhspublish.me/v1/embeddings" \
  -H "Authorization: Bearer $OPENAI_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"YOUR_EMBEDDING_MODEL","input":"要向量化的文本"}'
```

可用 embedding 模型随分组绑定变化，先查 `/v1/models` 确认。

---

## 7. 模型列表

```bash
curl "https://api.xhspublish.me/v1/models" -H "Authorization: Bearer $OPENAI_API_KEY"
```

返回 OpenAI 标准格式：

```json
{"object":"list","data":[{"id":"deepseek-v4.1-flash","object":"model"}, ...]}
```

只列当前 Key 所属分组可见的模型。匿名或无效 Key 一律 401。

---

## 8. 速率限制

响应头实时给出当前 Key 的窗口余量：

| 头 | 含义 |
|---|---|
| `x-ratelimit-limit` | 窗口内请求上限 |
| `x-ratelimit-remaining` | 窗口内剩余请求数 |
| `x-ratelimit-reset` | 窗口重置的 Unix 时间戳（秒） |

另有调用频率、并发与上游额度三层限制，触发时返回 429，按 `x-ratelimit-reset` 退避重试。

同时每个响应都带 `x-request-id`（网关侧）与 `x-client-request-id`，排障时提供前者。

---

## 9. 错误码

| HTTP | `code` | 含义 | 处理 |
|---:|---|---|---|
| 401 | `API_KEY_REQUIRED` | 请求没带 Key | 补鉴权头 |
| 401 | `INVALID_API_KEY` | Key 无效、被停用或未绑定分组 | 换 Key 或给 Key 加分组 |
| 400 | `invalid_request` | 请求体不合法，如 JSON 语法错、缺 `model` | 修请求体 |
| 400 | `model_not_found` | Key 所属分组里没有这个 `model` | 查 `/v1/models` 取准确模型名 |
| 400 | `invalid_image` | 图片无法解码或格式不支持 | 换图源或格式 |
| 403 | 上游策略拦截 | 上游模型安全策略拒绝，如 `cyber_policy` | 改提示词或换模型 |
| 429 | `server_is_overloaded` / 限流 | 上游过载或触发本站限流 | 指数退避重试 |
| 5xx | 上游不可用 | 上游异常，返回 `upstream_unavailable` + `Retry-After` | 按 `Retry-After` 重试；仍有问题带 `x-request-id` 找客服 |

未匹配到路由返回纯文本 `404 page not found`。

错误响应体统一是 `{"code":"...","message":"..."}` 或 OpenAI 风格的 `{"error":{...}}`，两种都按上述表处理即可。

---

## 10. 排障顺序

1. `GET /v1/models` —— 确认 Key 有效、模型名在清单里。
2. 单条非流式请求 —— 排除流式解析问题。
3. 换直连端点 `origin.xhspublish.me` —— 区分 CDN 与源站。
4. 带上 `x-request-id` 联系客服 —— 定位具体上游调用。

服务整体健康可直接看 <https://api.xhspublish.me/ready>，返回 `ready: true` 与当前 `version`。
