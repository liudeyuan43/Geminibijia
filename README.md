# 比价助手（已内置多多进宝真实接口 + Capacitor 自动打包 APK）

## 1. 部署多多进宝真实查价后端（免费）
1. 将本包传到 GitHub。
2. 登录 Render（render.com）新建 Web Service，选中仓库，Root Directory 填 `backend`，Start Command 填 `node server.js`。
3. 在 Environment Variables 填入你的 3 个多多进宝密钥（切勿写入代码）：
   - `PDD_CLIENT_ID`
   - `PDD_CLIENT_SECRET`
   - `PDD_PID`
4. 部署完成后得到 `https://你的服务.onrender.com`，填进 App 右上角「设置」并点击「检测连通性」即可实时搜索拼多多真实商品与领券直达链接。

## 2. 生成 Android APK
推送到 GitHub 后打开 **Actions → Build Capacitor Android APK → Artifacts** 下载 `app-debug.apk`。
