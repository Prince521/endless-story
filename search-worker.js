/**
 * 无尽故事 · 检索代理（Cloudflare Worker）
 * ------------------------------------------------------------
 * 用途：让「线上网页版」也能联网检索。
 * 部署：https://dash.cloudflare.com → Workers & Pages → 创建 Worker
 *       → 把本文件内容整段粘贴进去 → 部署
 *       → 得到形如 https://xxx.yyy.workers.dev 的地址
 *       → 填进游戏 ⚙ →「检索代理地址」
 *
 * 接口：GET /?q=关键词&n=5
 * 返回：{ "engine": "360", "query": "...", "results": [{"title","snippet","url"}] }
 */

const CORS = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "*",
  "Access-Control-Allow-Methods": "GET, OPTIONS",
  "Content-Type": "application/json; charset=utf-8",
};

const UA =
  "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 " +
  "(KHTML, like Gecko) Chrome/131.0 Safari/537.36";

function clean(s) {
  return String(s || "")
    .replace(/<script[\s\S]*?<\/script>/gi, " ")
    .replace(/<style[\s\S]*?<\/style>/gi, " ")
    .replace(/<[^>]+>/g, " ")
    .replace(/&nbsp;/g, " ")
    .replace(/&amp;/g, "&")
    .replace(/&lt;/g, "<")
    .replace(/&gt;/g, ">")
    .replace(/&quot;/g, '"')
    .replace(/&#39;/g, "'")
    .replace(/\s+/g, " ")
    .trim();
}

function parseH3(page, n) {
  const out = [];
  const parts = String(page).split(/<h3[^>]*>/i).slice(1);
  for (const part of parts) {
    if (out.length >= n) break;
    const m = part.match(/<a[^>]*href="([^"]+)"[^>]*>([\s\S]*?)<\/a>/i);
    if (!m) continue;
    const title = clean(m[2]);
    if (!title || title.length < 2) continue;
    let body = part.slice(m.index + m[0].length);
    body = body.split(/<(?:div|li)[^>]+class="[^"]*res/i)[0];
    let snippet = clean(body);
    if (snippet.length > 220) snippet = snippet.slice(0, 220);
    out.push({ title, snippet, url: m[1] });
  }
  return out;
}

async function fetchText(url) {
  const res = await fetch(url, {
    headers: {
      "User-Agent": UA,
      "Accept-Language": "zh-CN,zh;q=0.9",
      Accept: "text/html,application/xhtml+xml",
    },
    redirect: "follow",
  });
  return await res.text();
}

async function search(q, n) {
  const enc = encodeURIComponent(q);

  // 1) 百度（可能弹安全验证）
  try {
    const page = await fetchText("https://www.baidu.com/s?wd=" + enc);
    if (!/安全验证|验证码/.test(page)) {
      const r = parseH3(page, n);
      if (r.length) return { engine: "baidu", results: r };
    }
  } catch (e) {}

  // 2) 360 搜索
  try {
    const page = await fetchText("https://www.so.com/s?q=" + enc);
    const r = parseH3(page, n);
    if (r.length) return { engine: "360", results: r };
  } catch (e) {}

  // 3) 必应
  try {
    const page = await fetchText("https://www.bing.com/search?q=" + enc + "&setlang=zh-CN");
    const r = parseH3(page, n);
    if (r.length) return { engine: "bing", results: r };
  } catch (e) {}

  return { engine: null, results: [] };
}

export default {
  async fetch(request) {
    if (request.method === "OPTIONS") {
      return new Response(null, { status: 204, headers: CORS });
    }
    const url = new URL(request.url);
    const q = (url.searchParams.get("q") || "").trim();
    const n = Math.min(10, Math.max(1, parseInt(url.searchParams.get("n") || "5", 10) || 5));
    if (!q) {
      return new Response(JSON.stringify({ error: "缺少 q" }), { status: 400, headers: CORS });
    }
    try {
      const r = await search(q, n);
      return new Response(JSON.stringify({ engine: r.engine, query: q, results: r.results }), {
        headers: CORS,
      });
    } catch (e) {
      return new Response(JSON.stringify({ error: String(e), results: [] }), {
        status: 500,
        headers: CORS,
      });
    }
  },
};
