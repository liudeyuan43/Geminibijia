# 极速比价 PriceSwift（国内全网比价 App + 自动打包 APK）

面向国内网购用户的全网自动比价项目：支持粘贴淘宝口令 / 京东 / 拼多多 / 抖音商品链接，自动解析并按「券后含运费到手价」从低到高排序，一键 Deep Link 直达目标购物 App。

## 一、3 分钟上传 GitHub 并自动生成 APK（无需安装 Android Studio）

1. 在你的 GitHub 账号新建一个仓库（例如 `price-swift`）。
2. 解压本压缩包，将里面的全部文件（**务必包含隐藏文件夹 `.github/`**）推送或上传到仓库的 `main` 分支：
   ```bash
   git init
   git add .
   git commit -m "init: PriceSwift Flutter + FastAPI"
   git branch -M main
   git remote add origin https://github.com/<你的用户名>/price-swift.git
   git push -u origin main
   ```
3. 打开 GitHub 仓库顶部的 **Actions** 页面，等待 `Build Android APK` 运行完成（约 3 分钟）。
4. 点进运行记录，在底部 **Artifacts** 区域下载 `price-swift-android-apk`，解压即可得到 `app-release.apk`，传到安卓手机直接安装。

## 二、让 App 识别任意真实购物链接（部署后端服务）

App 客户端默认内置演示模式；要识别你从淘宝/京东/拼多多复制的任意真实链接并拉取实时全网最低价，只需运行 `services/aggregator_api`：

```bash
cd services/aggregator_api
pip install -r requirements.txt
cp ../../.env.example .env   # 填入你申请的淘宝客 / 京东联盟 / 多多进宝 Key
uvicorn main:app --host 0.0.0.0 --port 8000
```

部署到云服务器（或 Railway / Render / 阿里云函数计算）后，在 App 右上角「设置」中填入你的后端地址（如 `https://api.yourdomain.com`），即可开启全网真实商品解析与比价。

## 三、目录结构

- `apps/flutter_app/`：Flutter 3.x 客户端（Impeller 渲染引擎 120Hz 丝滑滚动、剪贴板链接自动识别、Deep Link 直达淘宝/京东/拼多多/抖音 App）
- `services/aggregator_api/`：Python FastAPI 后端（短链重定向追踪、平台与商品 ID 提取、联盟 API 并发比价聚合）
- `scripts/patch_manifest.py`：自动为 Android 注入网络权限与国内主流电商 App 唤起协议白名单
- `.github/workflows/build-apk.yml`：GitHub Actions 自动云端编译 Android Release APK
