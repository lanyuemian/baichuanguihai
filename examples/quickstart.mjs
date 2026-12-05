/**
 * 百川归海最小接入示例（Node.js）
 *
 * 用法：
 *   export OPENAI_API_KEY="sk-你的密钥"
 *   node examples/quickstart.mjs
 *   node examples/quickstart.mjs --model gpt-6-luna --stream
 */

import OpenAI from "openai";

const BASE_URL = "https://api.xhspublish.me/v1";
const DEFAULT_MODEL = "deepseek-v4.1-flash";

function parseArgs(argv) {
  const out = { model: DEFAULT_MODEL, prompt: "用三句话说明你是什么模型。", stream: false };
  for (let i = 0; i < argv.length; i += 1) {
    const a = argv[i];
    if (a === "--model") out.model = argv[++i];
    else if (a === "--prompt") out.prompt = argv[++i];
    else if (a === "--stream") out.stream = true;
  }
  return out;
}

async function main() {
  const args = parseArgs(process.argv.slice(2));
  const apiKey = process.env.OPENAI_API_KEY;
  if (!apiKey) {
    console.error("缺少 OPENAI_API_KEY 环境变量");
    process.exit(2);
  }

  const client = new OpenAI({ apiKey, baseURL: BASE_URL });

  const list = await client.models.list();
  const ids = list.data.map((m) => m.id);
  if (!ids.includes(args.model)) {
    console.warn(`警告：${args.model} 不在当前 Key 的模型列表里`);
    console.warn(`可用模型（前 10 个）：${ids.slice(0, 10).join(", ")}`);
  }

  if (args.stream) {
    const stream = await client.chat.completions.create({
      model: args.model,
      messages: [{ role: "user", content: args.prompt }],
      stream: true,
    });
    console.log("--- 流式输出 ---");
    for await (const chunk of stream) {
      const delta = chunk.choices?.[0]?.delta?.content;
      if (delta) process.stdout.write(delta);
    }
    process.stdout.write("\n");
    return;
  }

  const resp = await client.chat.completions.create({
    model: args.model,
    messages: [{ role: "user", content: args.prompt }],
  });
  console.log("--- 回答 ---");
  console.log(resp.choices[0].message.content);
  if (resp.usage) {
    console.log("\n--- 用量 ---");
    console.log(`输入 ${resp.usage.prompt_tokens} / 输出 ${resp.usage.completion_tokens}`);
  }
}

main().catch((err) => {
  console.error("请求失败：", err?.message ?? err);
  process.exit(1);
});
