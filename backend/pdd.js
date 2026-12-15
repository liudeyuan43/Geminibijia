import crypto from 'node:crypto';

const PDD_GATEWAY = 'https://gw-api.pinduoduo.com/api/router';

/**
 * 拼多多开放平台 POP 签名规则：
 * 1. 所有非空参数按 key 字典序升序排列
 * 2. 拼接为 key1value1key2value2...
 * 3. 首尾拼接 client_secret
 * 4. MD5 后转大写
 */
export function signPddParams(params, clientSecret) {
  const sortedKeys = Object.keys(params)
    .filter((k) => params[k] !== undefined && params[k] !== null && params[k] !== '' && k !== 'sign')
    .sort();
  let raw = clientSecret;
  for (const k of sortedKeys) {
    raw += k + String(params[k]);
  }
  raw += clientSecret;
  return crypto.createHash('md5').update(raw, 'utf8').digest('hex').toUpperCase();
}

export function parseSalesTip(tip) {
  if (typeof tip === 'number') return tip;
  const s = String(tip || '').trim();
  const m = s.match(/([0-9.]+)\s*(万)?/);
  if (!m) return 0;
  const num = parseFloat(m[1]) || 0;
  return m[2] ? Math.round(num * 10000) : Math.round(num);
}

function mapMerchantType(merchantType, mallName) {
  const name = String(mallName || '');
  if (name.includes('官方旗舰店') || name.includes('旗舰店') || merchantType === 3) return '旗舰店';
  if (name.includes('百亿补贴') || name.includes('自营')) return '自营';
  return '普通店';
}

async function callPddApi(type, bizParams) {
  const clientId = process.env.PDD_CLIENT_ID;
  const clientSecret = process.env.PDD_CLIENT_SECRET;
  if (!clientId || !clientSecret) {
    throw new Error('未配置 PDD_CLIENT_ID / PDD_CLIENT_SECRET 环境变量');
  }

  const params = {
    type,
    client_id: clientId,
    timestamp: String(Math.floor(Date.now() / 1000)),
    data_type: 'JSON',
    ...bizParams
  };
  params.sign = signPddParams(params, clientSecret);

  const body = new URLSearchParams(params);
  const res = await fetch(PDD_GATEWAY, {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded;charset=utf-8' },
    body: body.toString()
  });

  if (!res.ok) {
    throw new Error(`拼多多接口 HTTP ${res.status}`);
  }
  const data = await res.json();
  if (data.error_response) {
    throw new Error(`PDD ${data.error_response.error_code}: ${data.error_response.error_msg}`);
  }
  return data;
}

export async function generatePddJumpUrl(goodsSign) {
  const pid = process.env.PDD_PID;
  if (!pid || !goodsSign) return 'https://mobile.yangkeduo.com/';
  try {
    const data = await callPddApi('pdd.ddk.goods.promotion.url.generate', {
      p_id: pid,
      goods_sign_list: JSON.stringify([goodsSign]),
      generate_schema_url: 'true',
      generate_short_url: 'true'
    });
    const list = data?.goods_promotion_url_generate_response?.goods_promotion_url_list || [];
    const first = list[0] || {};
    return first.mobile_short_url || first.short_url || first.url || 'https://mobile.yangkeduo.com/';
  } catch {
    return 'https://mobile.yangkeduo.com/';
  }
}

export async function searchPddGoods(keyword, pageSize = 12) {
  const pid = process.env.PDD_PID;
  const biz = {
    keyword: String(keyword || '').trim(),
    page: '1',
    page_size: String(pageSize)
  };
  if (pid) biz.pid = pid;

  const data = await callPddApi('pdd.ddk.goods.search', biz);
  const goodsList = data?.goods_search_response?.goods_list || [];

  const mapped = await Promise.all(
    goodsList.slice(0, 10).map(async (g, idx) => {
      const priceYuan = Number(((g.min_group_price || 0) / 100).toFixed(2));
      const couponYuan = Number(((g.coupon_discount || 0) / 100).toFixed(2));
      const couponPrice = Math.max(0.01, Number((priceYuan - couponYuan).toFixed(2)));
      const shopType = mapMerchantType(g.merchant_type, g.mall_name);
      const jumpUrl = await generatePddJumpUrl(g.goods_sign);

      return {
        id: g.goods_sign || `pdd_${idx}`,
        platform: '拼多多',
        title: g.goods_name || '拼多多商品',
        image: g.goods_thumbnail_url || g.goods_image_url || '',
        price: priceYuan,
        couponPrice,
        freight: 0,
        shopType,
        shopScore: g.serv_txt === '高' ? 4.9 : 4.7,
        mallName: g.mall_name || '拼多多店铺',
        sales: parseSalesTip(g.sales_tip),
        goodRate: 0.95,
        afterSale: ['退货政策', '七天无理由'],
        history30d: [priceYuan, couponPrice],
        webUrl: jumpUrl,
        jumpUrl
      };
    })
  );

  return mapped;
}
