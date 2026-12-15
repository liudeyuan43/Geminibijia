import http from 'node:http';
import { URL } from 'node:url';
import { calcScore } from './score.js';

const PORT = Number(process.env.PORT || 8080);

// 在此处接入真实的淘宝联盟 / 京东联盟 / 多多进宝官方接口（密钥均从 process.env 读取）
async function fetchTaobaoUnion(keyword) {
  if (!process.env.TAOBAO_APP_KEY) return [];
  // 调用 taobao.tbk.dg.material.optional.upgrade 并映射为统一字段
  return [];
}

async function fetchJdUnion(keyword) {
  if (!process.env.JD_APP_KEY) return [];
  // 调用 jd.union.open.goods.query 并映射为统一字段
  return [];
}

async function fetchPddUnion(keyword) {
  if (!process.env.PDD_CLIENT_ID) return [];
  // 调用 pdd.ddk.goods.search 并映射为统一字段
  return [];
}

function getMedian(items) {
  if (!items.length) return 0;
  const arr = items.map((i) => i.couponPrice).sort((a, b) => a - b);
  const mid = Math.floor(arr.length / 2);
  return arr.length % 2 !== 0 ? arr[mid] : (arr[mid - 1] + arr[mid]) / 2;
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
    res.end(JSON.stringify({ status: 'ok' }));
    return;
  }

  if (parsed.pathname === '/api/search') {
    const q = (parsed.searchParams.get('q') || '').trim();
    if (!q) {
      res.writeHead(400);
      res.end(JSON.stringify({ error: 'missing query q' }));
      return;
    }

    const [tb, jd, pdd] = await Promise.all([
      fetchTaobaoUnion(q),
      fetchJdUnion(q),
      fetchPddUnion(q)
    ]);

    const items = [...tb, ...jd, ...pdd].sort((a, b) => a.couponPrice - b.couponPrice);
    const median = getMedian(items);
    const scoredItems = items.map((item) => ({
      ...item,
      scoreResult: calcScore(item, median)
    }));

    res.writeHead(200);
    res.end(JSON.stringify({ query: q, medianPrice: median, items: scoredItems }));
    return;
  }

  res.writeHead(404);
  res.end(JSON.stringify({ error: 'not found' }));
});

server.listen(PORT, () => {
  console.log(`Bijia aggregator backend listening on http://0.0.0.0:${PORT}`);
});
