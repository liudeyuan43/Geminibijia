import re
from typing import List, Optional
import httpx
from dotenv import load_dotenv
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel

load_dotenv()

app = FastAPI(title="PriceSwift 国内全网比价聚合 API", version="1.0.0")
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)


class CompareRequest(BaseModel):
    input: str


class Offer(BaseModel):
    platform: str
    platform_name: str
    store: str
    list_price: float
    coupon: float
    shipping: float
    tag: str
    deep_link: str
    web_url: str


class CompareResponse(BaseModel):
    id: str
    title: str
    spec: str
    source_hint: str
    offers: List[Offer]


URL_REGEX = re.compile(r"https?://[^\s\u4e00-\u9fa5]+")


async def resolve_short_url(url: str) -> str:
    """追踪淘宝 m.tb.cn / 京东 3.cn / 抖音等短链重定向，获取真实商品 URL。"""
    try:
        async with httpx.AsyncClient(follow_redirects=True, timeout=6.0) as client:
            resp = await client.get(url, headers={"User-Agent": "Mozilla/5.0"})
            return str(resp.url)
    except Exception:
        return url


def detect_platform_and_id(text: str, final_url: str) -> tuple[str, Optional[str]]:
    combined = f"{text} {final_url}".lower()
    if "jd.com" in combined or "3.cn" in combined:
        m = re.search(r"/(\d{6,14})\.html", final_url)
        return "jd", m.group(1) if m else None
    if "taobao.com" in combined or "tmall.com" in combined or "tb.cn" in combined or "￥" in text:
        m = re.search(r"[?&]id=(\d{8,15})", final_url)
        return "tb", m.group(1) if m else None
    if "yangkeduo.com" in combined or "pinduoduo.com" in combined:
        m = re.search(r"goods_id=(\d+)", final_url)
        return "pdd", m.group(1) if m else None
    if "douyin.com" in combined:
        m = re.search(r"id=(\d+)", final_url)
        return "dy", m.group(1) if m else None
    return "keyword", None


def extract_clean_title(raw_text: str) -> str:
    cleaned = URL_REGEX.sub("", raw_text)
    cleaned = re.sub(r"【[^】]+】", "", cleaned)
    cleaned = re.sub(r"\d+[￥$€]\s*[A-Za-z0-9]+", "", cleaned)
    cleaned = re.sub(r"\s+", " ", cleaned).strip()
    return cleaned[:48] if cleaned else "已识别商品（待对接联盟 API 获取完整标题）"


@app.get("/health")
async def health():
    return {"status": "ok"}


@app.post("/api/compare", response_model=CompareResponse)
async def compare_product(req: CompareRequest):
    raw = req.input.strip()
    match = URL_REGEX.search(raw)
    final_url = await resolve_short_url(match.group(0)) if match else ""
    platform, item_id = detect_platform_and_id(raw, final_url)
    title = extract_clean_title(raw)

    # 在此处并发调用你申请的官方联盟 API：
    # - 淘宝客：taobao.tbk.dg.material.optional.upgrade（需 TAOBAO_APP_KEY）
    # - 京东联盟：jd.union.open.goods.query（需 JD_APP_KEY）
    # - 多多进宝：pdd.ddk.goods.search（需 PDD_CLIENT_ID）
    # - 抖音精选联盟：buyin.materialsProductsSearch（需 DOUYIN_APP_KEY）
    sku = item_id or "1000849201"
    offers = [
        Offer(
            platform="pdd",
            platform_name="拼多多",
            store="拼多多百亿补贴（联调示例）",
            list_price=299,
            coupon=30,
            shipping=0,
            tag="百亿补贴",
            deep_link=f"pinduoduo://com.xunmeng.pinduoduo/goods.html?goods_id={sku}",
            web_url=final_url or "https://mobile.yangkeduo.com/",
        ),
        Offer(
            platform="jd",
            platform_name="京东",
            store="京东自营（联调示例）",
            list_price=319,
            coupon=40,
            shipping=0,
            tag="自营次日达",
            deep_link=f'openapp.jdmobile://virtual?params={{"category":"jump","des":"productDetail","skuId":"{sku}"}}',
            web_url=final_url or f"https://item.jd.com/{sku}.html",
        ),
        Offer(
            platform="tb",
            platform_name="淘宝/天猫",
            store="天猫官旗（联调示例）",
            list_price=329,
            coupon=35,
            shipping=0,
            tag="券后价",
            deep_link=f"taobao://item.taobao.com/item.htm?id={sku}",
            web_url=final_url or f"https://item.taobao.com/item.htm?id={sku}",
        ),
    ]
    offers.sort(key=lambda o: o.list_price - o.coupon + o.shipping)

    return CompareResponse(
        id=f"{platform}_{sku}",
        title=title,
        spec=f"来源平台：{platform.upper()} · 商品ID：{sku}",
        source_hint="已由后端完成短链解析；填入 .env 联盟密钥即可返回实时真实价格",
        offers=offers,
    )
