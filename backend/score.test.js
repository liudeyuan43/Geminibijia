import { calcScore } from './score.js';

const medianPrice = 100;
const testCases = [
  { name: '自营低价高好评全售后', item: { couponPrice: 88, goodRate: 0.98, shopType: '自营', sales: 60000, afterSale: ['退货政策', '运费险', '七天无理由'] } },
  { name: '旗舰店中位价标准售后', item: { couponPrice: 100, goodRate: 0.94, shopType: '旗舰店', sales: 12000, afterSale: ['退货政策', '七天无理由'] } },
  { name: '普通店偏高价低销量', item: { couponPrice: 125, goodRate: 0.85, shopType: '普通店', sales: 300, afterSale: ['七天无理由'] } },
  { name: '普通店超低价无运费险', item: { couponPrice: 75, goodRate: 0.90, shopType: '普通店', sales: 2500, afterSale: ['七天无理由'] } }
];

for (const tc of testCases) {
  const result = calcScore(tc.item, medianPrice);
  console.log(tc.name, '=>', JSON.stringify(result));
}
