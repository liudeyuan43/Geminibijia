import { calcScore } from './score.js';
import { signPddParams, parseSalesTip } from './pdd.js';

const sign = signPddParams({ type: 'pdd.ddk.goods.search', client_id: 'demo', timestamp: '1700000000' }, 'secret');
console.log('PDD MD5 sign length:', sign.length, 'uppercase:', sign === sign.toUpperCase());
console.log('parseSalesTip("6.9万+"):', parseSalesTip('6.9万+'));
console.log('calcScore sample:', JSON.stringify(calcScore({ couponPrice: 42.9, goodRate: 0.96, shopType: '旗舰店', sales: 69000, afterSale: ['退货政策', '七天无理由'] }, 46.3)));
