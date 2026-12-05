<div align="center">

<img src="assets/logo-mark.svg" width="88" height="88" alt="百川归海">

# 百川归海 · BAICHUAN GUIHAI

**多路模型，统一入口**

一个 OpenAI 兼容端点，接入 Claude / GPT / Gemini / Grok / DeepSeek / Qwen / Kimi / MiniMax / 智谱 / 生图模型。

[![站点](https://img.shields.io/badge/门户-www.baichuanguihai.com-1f6feb?style=flat-square)](https://www.baichuanguihai.com)
[![API](https://img.shields.io/badge/API-api.xhspublish.me-2dd4bf?style=flat-square)](https://api.xhspublish.me)
[![运行状态](https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Fapi.xhspublish.me%2Fready&query=ready&label=%E8%BF%90%E8%A1%8C%E7%8A%B6%E6%80%81&color=3fb950&style=flat-square)](https://api.xhspublish.me/ready)
[![模型](https://img.shields.io/badge/模型广场-24%20models-58a6ff?style=flat-square)](https://api.xhspublish.me/model-plaza)

[快速开始](#快速开始) · [模型与价格](#模型与价格) · [接入方式](#接入方式) · [常见问题](#常见问题) · [接口与限额](docs/API.md)

</div>

---

## 这是什么

百川归海是一个 **AI 模型 API 聚合网关**：把多家上游厂商、多个账号、多条线路收在同一个出口后面，对外只暴露一个与 OpenAI 协议兼容的地址。

对你的代码来说，它就是一个 `base_url`。

```diff
- base_url = "https://api.openai.com/v1"
+ base_url = "https://api.xhspublish.me/v1"
```

其余参数、SDK、流式解析、函数调用、视觉输入全部不动。

| 你原来要做的 | 用百川归海之后 |
|---|---|
| 逐个平台注册、逐个维护 Key、逐个充值 | 一个账号一个 Key，统一余额 |
| 每家 SDK 各写一套适配 | OpenAI SDK 直接可用，只换 `base_url` |
| 上游抖动自己写重试与降级 | 网关侧多线路调度，客户端无感知 |
| 费用散落在四个后台，月底手工对账 | 每次调用的 token、费用、请求 ID 一次查清 |
| 模型换版本要改代码改配置 | 换一个 `model` 字符串 |

> 站点声明：本服务**不向中国大陆地区提供**，不支持中国大陆地区用户注册与使用。

---

## 快速开始

三步，通常五分钟内跑通第一个请求。

**1. 注册并建 Key**

打开 [控制台](https://api.xhspublish.me/register) 注册，登录后在 **API Keys** 页面新建密钥，绑定可用分组。

**2. 拿模型名**

到 [模型广场](https://api.xhspublish.me/model-plaza) 选一个模型，复制它的 `model` 名（例：`deepseek-v4.1-flash`）。

**3. 发请求**

```bash
export OPENAI_BASE_URL="https://api.xhspublish.me/v1"
export OPENAI_API_KEY="sk-你的密钥"

curl "$OPENAI_BASE_URL/chat/completions" \
  -H "Authorization: Bearer $OPENAI_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"deepseek-v4.1-flash","messages":[{"role":"user","content":"你好"}]}'
```

Python：

```python
from openai import OpenAI

client = OpenAI(
    api_key="sk-你的密钥",
    base_url="https://api.xhspublish.me/v1",
)

resp = client.chat.completions.create(
    model="deepseek-v4.1-flash",
    messages=[{"role": "user", "content": "你好"}],
)
print(resp.choices[0].message.content)
```

Node.js：

```javascript
import OpenAI from "openai";

const client = new OpenAI({
  apiKey: process.env.OPENAI_API_KEY,
  baseURL: "https://api.xhspublish.me/v1",
});

const resp = await client.chat.completions.create({
  model: "deepseek-v4.1-flash",
  messages: [{ role: "user", content: "你好" }],
});
console.log(resp.choices[0].message.content);
```

---

## 模型与价格

完整清单见 [模型广场](https://api.xhspublish.me/model-plaza)（实时聚合，价格以页面为准）。下表为 **2026-12-05** 快照，单位 **USD / 1M tokens**。

### 文本模型

| 模型 | 厂商 | 输入 | 输出 | 缓存读 |
|---|---|---:|---:|---:|
| `deepseek-v4.1-flash-1017慢速版` | DeepSeek | 0.1000 | 0.4000 | 0.0020 |
| `deepseek-v4.1-flash` | DeepSeek | 0.1500 | 0.6000 | 0.0030 |
| `deepseek-v4.1-flash-1017` | DeepSeek | 0.1500 | 0.6000 | 0.0030 |
| `deepseek-v4.1` | DeepSeek | 0.2000 | 0.8000 | — |
| `gpt-6-luna` | OpenAI | 0.5775 | 2.8875 | 0.0578 |
| `qwen3.8-flash` | 阿里 | 0.7480 | 2.5245 | 0.0935 |
| `gemini-3-flash` | Google | 1.1550 | 6.9300 | 0.1155 |
| `claude-opus-5-5` | Anthropic | 1.3200 | 6.6000 | 0.0660 |
| `qwen3.8-max` | 阿里 | 1.3200 | 3.9600 | 0.2640 |
| `claude-haiku-5-5` | Anthropic | 1.5400 | 7.7000 | 0.1540 |
| `grok-4.7` | xAI | 1.5400 | 4.6200 | 0.3850 |
| `kimi-k3.1-pro` | Kimi | 1.4300 | 7.4800 | 0.1430 |
| `gemini-3.6-flash` / `gemini-3.8-flash` | Google | 1.7325 | 8.6625 | 0.1733 |
| `minimax-m3.1-flash` | MiniMax | 2.4200 | 9.6800 | 0.2420 |

### 破甲（无审查）与生图

| 模型 | 类型 | 价格 |
|---|---|---:|
| `deepseek-v4.1-flash-abliterated破甲版` | token | 0.44 / 1.76 per 1M |
| `glm-5.3-flash-abliterated破甲版` | token | 0.59 / 1.97 per 1M |
| `deepseek-v4.1-flash-uncensored破甲版` | token | 1.39 / 4.16 per 1M |
| `nano-banana-pro` / `nano-banana-2.1` | 生图 | 0.03 / 张 |
| `gpt-image-2` / `gpt-image-2.5` | 生图 | 0.005 / 张 |
| `gemini-3.1-flash-image` | 生图 | 0.04 / 张 |
| `doubao-seedream-5` | 生图 | 0.40 / 张 |

> 破甲版是上游社区微调权重，行为与官方版本不同，自行评估适用性。生图模型按张计费，与 token 价分开结算。

### 分组

| 分组 | 模型数 | 说明 |
|---|---:|---|
| 平台推荐 | 6 | 性价比首选，覆盖面最广 |
| DeepSeek | 6 | 全系 flash / pro / 慢速 / 破甲 |
| 其他国模 | 5 | Qwen、Kimi、MiniMax、智谱 |
| 生图 | 6 | 图像生成 |
| Google | 3 | Gemini flash 系 |
| 破甲 | 3 | 无审查微调权重 |
| Anthropic | 2 | Claude opus / haiku |
| OpenAI | 1 | gpt-6-luna |

---

## 接入方式

全站走 **OpenAI 兼容协议**，根地址 `https://api.xhspublish.me/v1`。另有直连源站端点 `https://origin.xhspublish.me`（不走 CDN，适合可直连网络，不自动故障转移）。

| 路由 | 用途 |
|---|---|
| `POST /v1/chat/completions` | 对话补全（支持 SSE 流式、函数调用、视觉输入） |
| `POST /v1/responses` | Responses API |
| `POST /v1/messages` | Anthropic Messages 协议（Claude Code 直连） |
| `POST /v1/images/generations` | 图像生成 |
| `POST /v1/images/edits` | 图像编辑 |
| `POST /v1/embeddings` | 向量化 |
| `GET /v1/models` | 当前 Key 可用模型列表 |

鉴权支持三种头：

```
Authorization: Bearer sk-xxxx
x-api-key: sk-xxxx
x-goog-api-key: sk-xxxx
```

### Claude Code

```powershell
$env:ANTHROPIC_BASE_URL="https://api.xhspublish.me"
$env:ANTHROPIC_AUTH_TOKEN="sk-你的密钥"
claude
```

```bash
export ANTHROPIC_BASE_URL="https://api.xhspublish.me"
export ANTHROPIC_AUTH_TOKEN="sk-你的密钥"
claude
```

### Codex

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

### 生图

```bash
curl "https://api.xhspublish.me/v1/images/generations" \
  -H "Authorization: Bearer $OPENAI_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"gpt-image-2","prompt":"一条河流汇入大海，矢量扁平风格","size":"1024x1024"}'
```

---

## 常见问题

**Q：能直接用我现有的 OpenAI 代码吗？**
能。改 `base_url` 和 Key 即可，SDK 版本、调用方式、流式解析都不动。LangChain、LlamaIndex、Dify、Cherry Studio、Chatbox、CC Switch 这类工具同样是填这两个字段。

**Q：价格为什么和厂商官网不一样？**
本站价由上游采购成本加统一服务费得出，多数模型低于官网直连价，部分高于（视线路与冗余成本）。模型广场每行都带厂商官方价对照，自己比。

**Q：怎么保证不中断？**
同一模型后面可挂多条上游线路，单条异常时网关侧切换，客户端拿到的是正常响应。关键业务建议客户端仍保留一层重试。

**Q：余额怎么算？**
按量扣减，充值进余额，每次调用按 token（或按张）实时扣。用量、费用、请求 ID 都在控制台可查。

**Q：支持国内网络直连吗？**
站点声明不向中国大陆地区提供。接入网络路径由使用者自行负责，本站不对网络可达性做承诺。

**Q：报 401 / 429 / 5xx 怎么办？**
401 是 Key 无效或未绑定分组；429 触发了网关限流或上游配额；5xx 是上游异常，可带 `x-request-id` 找客服定位。完整错误码表见 [docs/API.md](docs/API.md)。

---

## 仓库内容

| 路径 | 内容 |
|---|---|
| [docs/API.md](docs/API.md) | 接口清单、鉴权、请求示例、错误码、速率限制 |
| [docs/PRICING.md](docs/PRICING.md) | 价格口径、计费规则、缓存计价说明 |
| [docs/CLIENTS.md](docs/CLIENTS.md) | 各客户端与框架的接入配置 |
| [examples/](examples/) | 可直接运行的接入示例 |
| [scripts/fetch-models.ps1](scripts/fetch-models.ps1) | 拉取实时模型与价格快照 |
| [data/model-plaza-20261205.json](data/model-plaza-20261205.json) | 模型广场原始 JSON 快照 |

## 链接

- 门户：<https://www.baichuanguihai.com>
- 控制台：<https://api.xhspublish.me/dashboard>
- 模型广场：<https://api.xhspublish.me/model-plaza>
- 接入文档：<https://api.xhspublish.me/docs>
- 服务状态：<https://api.xhspublish.me/ready>

---

<div align="center">

**百川归海** · 多路模型，统一入口

</div>
