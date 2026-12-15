import http from 'node:http';
import { URL } from 'node:url';
import { calcScore } from './score.js';
import { searchPddGoods } from './pdd.js';

const PORT = Number(process.env.PORT || 8080);
const CACHE_TTL_MS = 10 * 60 * 1000;
const cache = new Map();

function getMedian(items) {
  if (!items.length) return 0;
  const arr = items.map((i) => i.couponPrice).sort((a, b) => a - b);
  const mid = Math.floor(arr.length / 2);
  return arr.length % 2 !== 0 ? arr[mid] : (arr[mid - 1] + arr[mid]) / 2;
}

function cleanKeyword(raw) {
  // 如果粘贴了拼多多/淘宝/京东分享文案，自动去掉 URL 和口令符号，提取商品关键词
  return String(raw || '')
    .replace(/https?:\/\/[^\s\u4e00-\u9fa5]+/g, ' ')
    .replace(/【[^】]+】/g, ' ')
    .replace(/\s+/g, ' ')
    .trim()
    .slice(0, 40);
}

const server = http.createServer(async (req, res) => {
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'GET, OPTIONS');
  res.setHeader('Content-Type', 'application/json; charset=utf-8');

  if (req.method === 'OPTIONS') {
    res.writeHead(204);
    res.end();
    return;
  }

  const parsed = new URL(req.url, `http://localhost:${PORT}`);
  if (parsed.pathname === '/health') {
    res.writeHead(200);
    res.end(JSON.stringify({
      status: 'ok',
      pddConfigured: Boolean(process.env.PDD_CLIENT_ID && process.env.PDD_CLIENT_SECRET)
    }));
    return;
  }

  if (parsed.pathname === '/api/search') {
    const rawQ = (parsed.searchParams.get('q') || '').trim();
    const keyword = cleanKeyword(rawQ) || rawQ;
    if (!keyword) {
      res.writeHead(400);
      res.end(JSON.stringify({ ok: false, error: 'missing query q' }));
      return;
    }

    const hit = cache.get(keyword);
    if (hit && Date.now() - hit.ts < CACHE_TTL_MS) {
      res.writeHead(200);
      res.end(JSON.stringify(hit.payload));
      return;
    }

    try {
      const pddItems = await searchPddGoods(keyword, 10);
      const items = pddItems.sort((a, b) => a.couponPrice - b.couponPrice);
      const median = getMedian(items);
      const scoredItems = items.map((item) => ({
        ...item,
        scoreResult: calcScore(item, median)
      }));

      const payload = {
        ok: true,
        keyword,
        count: scoredItems.length,
        medianPrice: median,
        items: scoredItems
      };
      cache.set(keyword, { ts: Date.now(), payload });
      res.writeHead(200);
      res.end(JSON.stringify(payload));
    } catch (err) {
      res.writeHead(502);
      res.end(JSON.stringify({ ok: false, error: String(err.message || err) }));
    }
    return;
  }

  res.writeHead(404);
  res.end(JSON.stringify({ ok: false, error: 'not found' }));
});

server.listen(PORT, () => {
  console.log(`Bijia PDD backend listening on http://0.0.0.0:${PORT}`);
});
