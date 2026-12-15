# 比价助手 · Capacitor 套壳 APK + Node.js 聚合后端

严格按照「H5 套壳打包 APK + 5 维性价比评分 + 联盟 API 后端聚合」方案构建。

## 打包 Android APK（两种方式任选）

### 方式 A：上传 GitHub 自动云端生成 APK（推荐，无需本地装 Android Studio）
1. 解压后把全部文件推送到你的 GitHub 仓库 `main` 分支。
2. 打开仓库 **Actions** → 等待 `Build Capacitor Android APK` 运行完成 → 在 **Artifacts** 下载 `app-debug.apk`。

### 方式 B：本地电脑 Capacitor 打包
```bash
npm install
npx cap add android
npx cap sync android
npx cap open android
```
在 Android Studio 中点击 **Build → Build Bundle(s) / APK(s) → Build APK(s)**，即可产出 `app-debug.apk`；正式发布时在 Android Studio 配置签名密钥（Keystore）生成 Release APK。

## 后端接口与评分测试（第 2 期接入真实联盟数据）
```bash
cd backend
node score.test.js   # 运行 4 组性价比评分测试用例
node server.js       # 启动本地后端（配置 .env 中的联盟 API Key 后返回实时报价）
```
