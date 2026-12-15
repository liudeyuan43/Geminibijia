const SHOP_COEFF = { '自营': 1.0, '旗舰店': 0.8, '普通店': 0.6 };

export function getSalesCoeff(sales) {
  if (sales >= 50000) return 1.0;
  if (sales >= 10000) return 0.85;
  if (sales >= 2000) return 0.7;
  if (sales >= 500) return 0.55;
  return 0.4;
}

export function calcScore(item, medianPrice) {
  const safePrice = Math.max(0.01, Number(item.couponPrice) || 0.01);
  const safeMedian = Math.max(0.01, Number(medianPrice) || safePrice);
  const priceScore = Math.min(40, 40 * (safeMedian / safePrice));
  const goodRateScore = 20 * Math.max(0, Math.min(1, Number(item.goodRate) || 0));
  const shopScore = 15 * (SHOP_COEFF[item.shopType] ?? 0.6);
  const salesScore = 15 * getSalesCoeff(Number(item.sales) || 0);
  const validPolicies = ['退货政策', '运费险', '七天无理由'];
  const hits = Array.isArray(item.afterSale)
    ? item.afterSale.filter((x) => validPolicies.includes(x)).length
    : 0;
  const afterSaleScore = 10 * (hits / 3);
  const total = Math.round(priceScore + goodRateScore + shopScore + salesScore + afterSaleScore);

  let tier = '一般';
  if (total >= 80) tier = '高性价比';
  else if (total >= 60) tier = '中等';

  return {
    total,
    tier,
    breakdown: {
      price: Number(priceScore.toFixed(1)),
      goodRate: Number(goodRateScore.toFixed(1)),
      shop: Number(shopScore.toFixed(1)),
      sales: Number(salesScore.toFixed(1)),
      afterSale: Number(afterSaleScore.toFixed(1))
    }
  };
}
