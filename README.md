# Kalan · 長壽花

陪香港長者同照顧者，揀一頓更安心的餐。

Flutter 示範版。適合度跟餐廳星級分開計算，廣東話短句可以收窄附近選擇，檔案只留在這部裝置。飲食提示只供生活參考，不是醫療建議。

## 執行

需要 Flutter 3.50 或以上。

```bash
flutter pub get
flutter run -d chrome
flutter run
```

示範檔案是陳淑芬（高血壓、糖尿病），餐廳是將軍澳示例，不是即時搜尋結果。

## 範圍

- 健康狀況、同意提示、文字大小、照顧者模式
- 適合度（非常適合 / 大致適合 / 要揀餸 / 建議謹慎）
- 廣東話句子搜尋、收藏、街坊營養評價
- 好友、動態、分享菜式相片描述
- 好友推介只會留下適合度夠高的店
- 示範化驗摘要（不是真 OCR）
- 資料存在本機（`shared_preferences`）

正式版的 Cloud SQL、Vertex Gemini 同真實報告辨識未包括在這個 repo。相片描述是按餐牌旗標寫的示範句子。

## Android APK

推上 `main` 會跑 [Android APK](.github/workflows/android-apk.yml)。成品在 Actions 的 artifact `kalan-android-apk`。

這份 release APK 用 debug keystore 簽名，可以裝來示範，不能上 Play。本機：

```bash
flutter build apk --release
```

APK 在 `build/app/outputs/flutter-apk/app-release.apk`。

