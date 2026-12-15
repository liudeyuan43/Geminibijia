import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PriceSwiftApp());
}

class PriceSwiftApp extends StatelessWidget {
  const PriceSwiftApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '极速比价',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFF4D2A),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF4F5F9),
      ),
      home: const HomePage(),
    );
  }
}

class PlatformOffer {
  final String platform;
  final String platformName;
  final Color badgeColor;
  final String store;
  final double listPrice;
  final double coupon;
  final double shipping;
  final String tag;
  final String deepLink;
  final String webFallbackUrl;

  const PlatformOffer({
    required this.platform,
    required this.platformName,
    required this.badgeColor,
    required this.store,
    required this.listPrice,
    required this.coupon,
    required this.shipping,
    required this.tag,
    required this.deepLink,
    required this.webFallbackUrl,
  });

  double finalPrice({required bool applyCoupon, required bool includeShipping}) {
    var p = listPrice;
    if (applyCoupon) p -= coupon;
    if (includeShipping) p += shipping;
    return p < 0 ? 0 : p;
  }

  factory PlatformOffer.fromJson(Map<String, dynamic> j) {
    final code = (j['platform'] ?? 'tb').toString();
    final meta = _platformMeta(code);
    return PlatformOffer(
      platform: code,
      platformName: (j['platform_name'] ?? meta.$1).toString(),
      badgeColor: meta.$2,
      store: (j['store'] ?? '官方旗舰店').toString(),
      listPrice: (j['list_price'] as num?)?.toDouble() ?? 0,
      coupon: (j['coupon'] as num?)?.toDouble() ?? 0,
      shipping: (j['shipping'] as num?)?.toDouble() ?? 0,
      tag: (j['tag'] ?? '好价').toString(),
      deepLink: (j['deep_link'] ?? '').toString(),
      webFallbackUrl: (j['web_url'] ?? 'https://www.baidu.com').toString(),
    );
  }

  static (String, Color) _platformMeta(String code) {
    switch (code) {
      case 'pdd':
        return ('拼多多', const Color(0xFFE02E24));
      case 'jd':
        return ('京东', const Color(0xFFE1251B));
      case 'dy':
        return ('抖音商城', const Color(0xFF161823));
      case 'vph':
        return ('唯品会', const Color(0xFFF10180));
      default:
        return ('淘宝/天猫', const Color(0xFFFF5000));
    }
  }
}

class ProductResult {
  final String id;
  final String title;
  final String spec;
  final String sourceHint;
  final List<PlatformOffer> offers;

  const ProductResult({
    required this.id,
    required this.title,
    required this.spec,
    required this.sourceHint,
    required this.offers,
  });

  factory ProductResult.fromJson(Map<String, dynamic> j) {
    final rawOffers = (j['offers'] as List<dynamic>? ?? []);
    return ProductResult(
      id: (j['id'] ?? '').toString(),
      title: (j['title'] ?? '未命名商品').toString(),
      spec: (j['spec'] ?? '全网同款自动比价').toString(),
      sourceHint: (j['source_hint'] ?? '已解析').toString(),
      offers: rawOffers
          .map((e) => PlatformOffer.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _inputCtrl = TextEditingController();
  String _apiBaseUrl = '';
  bool _applyCoupon = true;
  bool _includeShipping = true;
  bool _loading = false;
  List<ProductResult> _results = _demoProducts();

  static List<ProductResult> _demoProducts() {
    return const [
      ProductResult(
        id: 'demo_1',
        title: 'AirQuiet Pro 旗舰头戴式主动降噪蓝牙耳机（曜石黑）',
        spec: '48dB 深度降噪 · 60小时续航 · 国行正品',
        sourceHint: '演示商品 · 接入后端后自动查实时全网价',
        offers: [
          PlatformOffer(
            platform: 'pdd',
            platformName: '拼多多',
            badgeColor: Color(0xFFE02E24),
            store: '拼多多百亿补贴品牌馆',
            listPrice: 1699,
            coupon: 150,
            shipping: 0,
            tag: '百亿补贴',
            deepLink: 'pinduoduo://com.xunmeng.pinduoduo/goods.html?goods_id=992014',
            webFallbackUrl: 'https://mobile.yangkeduo.com/',
          ),
          PlatformOffer(
            platform: 'jd',
            platformName: '京东',
            badgeColor: Color(0xFFE1251B),
            store: '京东自营官方旗舰店',
            listPrice: 1799,
            coupon: 180,
            shipping: 0,
            tag: '次日达',
            deepLink: 'openapp.jdmobile://virtual?params={"category":"jump","des":"productDetail","skuId":"1000849201"}',
            webFallbackUrl: 'https://m.jd.com/',
          ),
          PlatformOffer(
            platform: 'tb',
            platformName: '淘宝/天猫',
            badgeColor: Color(0xFFFF5000),
            store: '天猫官方旗舰店',
            listPrice: 1899,
            coupon: 220,
            shipping: 0,
            tag: '88VIP可叠',
            deepLink: 'taobao://item.taobao.com/item.htm?id=7482910421',
            webFallbackUrl: 'https://m.taobao.com/',
          ),
        ],
      ),
      ProductResult(
        id: 'demo_2',
        title: 'AeroSilk S5 11万转高速负离子护发吹风机（珍珠白）',
        spec: '恒温护发 · 磁吸风嘴 · 低噪轻量化',
        sourceHint: '演示商品 · 接入后端后自动查实时全网价',
        offers: [
          PlatformOffer(
            platform: 'jd',
            platformName: '京东',
            badgeColor: Color(0xFFE1251B),
            store: '京东家电自营旗舰店',
            listPrice: 499,
            coupon: 100,
            shipping: 0,
            tag: '以旧换新补',
            deepLink: 'openapp.jdmobile://virtual?params={"category":"jump","des":"productDetail","skuId":"1000888999"}',
            webFallbackUrl: 'https://m.jd.com/',
          ),
          PlatformOffer(
            platform: 'pdd',
            platformName: '拼多多',
            badgeColor: Color(0xFFE02E24),
            store: '拼多多百亿补贴专场',
            listPrice: 439,
            coupon: 30,
            shipping: 0,
            tag: '百亿补贴',
            deepLink: 'pinduoduo://com.xunmeng.pinduoduo/goods.html?goods_id=554120',
            webFallbackUrl: 'https://mobile.yangkeduo.com/',
          ),
        ],
      ),
    ];
  }

  Future<void> _pasteFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim() ?? '';
    if (text.isEmpty) {
      _toast('剪贴板为空，请先在购物 App 复制商品链接或口令');
      return;
    }
    _inputCtrl.text = text;
    await _runCompare(text);
  }

  Future<void> _runCompare(String rawInput) async {
    final query = rawInput.trim();
    if (query.isEmpty) {
      _toast('请输入商品名称或粘贴购物链接');
      return;
    }

    setState(() => _loading = true);
    try {
      if (_apiBaseUrl.isNotEmpty) {
        final uri = Uri.parse('$_apiBaseUrl/api/compare');
        final resp = await http
            .post(
              uri,
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({'input': query}),
            )
            .timeout(const Duration(seconds: 10));
        if (resp.statusCode == 200) {
          final decoded = jsonDecode(utf8.decode(resp.bodyBytes)) as Map<String, dynamic>;
          final item = ProductResult.fromJson(decoded);
          setState(() {
            _results = [item, ..._results.where((e) => e.id != item.id)];
          });
          _toast('已从后端解析并按最低价排序');
          return;
        }
        _toast('后端返回异常 (${resp.statusCode})，请检查服务配置');
      } else {
        final detected = _detectPlatform(query);
        _toast('已识别为 $detected 链接；配置后端 API 地址后即可拉取该商品真实全网最低价');
      }
    } catch (e) {
      _toast('请求失败：$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _detectPlatform(String text) {
    final lower = text.toLowerCase();
    if (lower.contains('tb.cn') || lower.contains('taobao') || lower.contains('tmall') || text.contains('￥')) {
      return '淘宝/天猫';
    }
    if (lower.contains('jd.com') || lower.contains('3.cn')) return '京东';
    if (lower.contains('yangkeduo') || lower.contains('pinduoduo')) return '拼多多';
    if (lower.contains('douyin')) return '抖音商城';
    return '关键词';
  }

  Future<void> _jumpToApp(PlatformOffer offer) async {
    final deepUri = Uri.tryParse(offer.deepLink);
    if (deepUri != null && await canLaunchUrl(deepUri)) {
      await launchUrl(deepUri, mode: LaunchMode.externalApplication);
      return;
    }
    final webUri = Uri.tryParse(offer.webFallbackUrl);
    if (webUri != null) {
      _toast('未检测到 ${offer.platformName} 客户端，已自动降级打开网页');
      await launchUrl(webUri, mode: LaunchMode.externalApplication);
    }
  }

  void _openSettingsDialog() {
    final ctrl = TextEditingController(text: _apiBaseUrl);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('后端比价 API 配置', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(
            hintText: '例如 https://api.yourdomain.com',
            helperText: '部署仓库内的 services/aggregator_api 后填入此处',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('取消')),
          FilledButton(
            onPressed: () {
              setState(() => _apiBaseUrl = ctrl.text.trim().replaceAll(RegExp(r'/$'), ''));
              Navigator.pop(ctx);
              _toast(_apiBaseUrl.isEmpty ? '已切换回本地演示模式' : '已保存后端地址');
            },
            child: const Text('保存'),
          ),
        ],
      ),
    );
  }

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
        slivers: [
          SliverAppBar(
            pinned: true,
            backgroundColor: Colors.white.withOpacity(0.95),
            surfaceTintColor: Colors.transparent,
            title: const Row(
              children: [
                Icon(Icons.bolt_rounded, color: Color(0xFFFF4D2A)),
                SizedBox(width: 6),
                Text('极速比价', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
              ],
            ),
            actions: [
              IconButton(
                onPressed: _openSettingsDialog,
                icon: const Icon(Icons.settings_outlined),
                tooltip: '配置后端 API',
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _inputCtrl,
                          textInputAction: TextInputAction.search,
                          onSubmitted: _runCompare,
                          decoration: InputDecoration(
                            hintText: '粘贴淘宝口令 / 京东 / 拼多多链接或搜商品名',
                            hintStyle: const TextStyle(fontSize: 13),
                            filled: true,
                            fillColor: Colors.white,
                            prefixIcon: const Icon(Icons.search, size: 20),
                            contentPadding: const EdgeInsets.symmetric(vertical: 12),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton.icon(
                        onPressed: _loading ? null : _pasteFromClipboard,
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF111827),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        icon: const Icon(Icons.content_paste_rounded, size: 16),
                        label: const Text('粘贴查价', style: TextStyle(fontSize: 13)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      FilterChip(
                        label: const Text('算券后到手价', style: TextStyle(fontSize: 12)),
                        selected: _applyCoupon,
                        onSelected: (v) => setState(() => _applyCoupon = v),
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        label: const Text('含运费比价', style: TextStyle(fontSize: 12)),
                        selected: _includeShipping,
                        onSelected: (v) => setState(() => _includeShipping = v),
                      ),
                      const Spacer(),
                      if (_loading)
                        const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
            sliver: SliverList.builder(
              itemCount: _results.length,
              itemBuilder: (context, index) {
                final item = _results[index];
                final sorted = List<PlatformOffer>.from(item.offers)
                  ..sort((a, b) => a
                      .finalPrice(applyCoupon: _applyCoupon, includeShipping: _includeShipping)
                      .compareTo(b.finalPrice(applyCoupon: _applyCoupon, includeShipping: _includeShipping)));
                final best = sorted.first;
                final bestPrice = best.finalPrice(applyCoupon: _applyCoupon, includeShipping: _includeShipping);

                return Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      Text(item.spec, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                      const SizedBox(height: 12),
                      ...sorted.asMap().entries.map((entry) {
                        final rank = entry.key;
                        final offer = entry.value;
                        final fp = offer.finalPrice(applyCoupon: _applyCoupon, includeShipping: _includeShipping);
                        final isLowest = rank == 0;
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: isLowest ? const Color(0xFFFFF5F2) : const Color(0xFFF9FAFB),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isLowest ? const Color(0xFFFFB4A1) : Colors.grey.shade200,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: offer.badgeColor,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  offer.platformName,
                                  style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(offer.store, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                                    Text(
                                      '标价 ¥${offer.listPrice.toStringAsFixed(0)} · 券 -¥${offer.coupon.toStringAsFixed(0)} · ${offer.shipping == 0 ? "包邮" : "运费¥${offer.shipping.toStringAsFixed(0)}"}',
                                      style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '¥${fp.toStringAsFixed(0)}',
                                    style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w800,
                                      color: isLowest ? const Color(0xFFFF4D2A) : const Color(0xFF111827),
                                    ),
                                  ),
                                  if (isLowest)
                                    const Text('全网最低', style: TextStyle(fontSize: 10, color: Color(0xFFFF4D2A), fontWeight: FontWeight.bold)),
                                ],
                              ),
                              const SizedBox(width: 8),
                              FilledButton(
                                onPressed: () => _jumpToApp(offer),
                                style: FilledButton.styleFrom(
                                  backgroundColor: isLowest ? const Color(0xFFFF4D2A) : const Color(0xFF111827),
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  minimumSize: Size.zero,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                ),
                                child: const Text('直达', style: TextStyle(fontSize: 12)),
                              ),
                            ],
                          ),
                        );
                      }),
                      if (sorted.length > 1)
                        Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            '已自动筛选最低价 ¥${bestPrice.toStringAsFixed(0)}（${best.platformName}）',
                            style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
