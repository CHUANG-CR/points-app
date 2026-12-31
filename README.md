# 集點管家（Points App）

以 **Flutter + Provider** 實作的「店家集點卡管理、消費集點紀錄與點數兌換管理」跨平台應用程式。不限消費類型，各類實體店家的集點卡皆可統一管理，並支援本機資料持久化儲存。

---

## 核心功能

* **集點卡總覽**：一覽各店家的集點進度與目前累積點數。
* **新增店家與集點規則**：自訂店家名稱、集點門檻與兌換目標。
* **消費集點紀錄**：記錄每次消費與點數異動，隨時追蹤集點歷程。
* **點數兌換管理**：達標後可進行點數兌換與扣點，自動同步更新狀態。
* **本機資料存檔**：透過 `SharedPreferences` 以 JSON 格式將資料儲存於本機，重啟 App 不遺失。

---

## 使用技術

* **框架**：Flutter (Dart)
* **狀態管理**：`provider`（單一 `ChangeNotifierProvider` 統一管理全域狀態）
* **本機儲存**：`shared_preferences`（JSON 序列化持久化）
* **支援平台**：Web（Chrome）、Android / iOS

---

## 專案架構

```text
points-app/
├── lib/
│   ├── main.dart                           # 應用程式入口與 Provider 注入
│   ├── providers/
│   │   └── drink_points_provider.dart      # 狀態管理與本機存檔邏輯
│   └── pages/
│       ├── shop_list_page.dart             # 店家集點卡列表頁
│       ├── add_shop_page.dart              # 新增店家頁
│       ├── consume_records_page.dart       # 消費集點紀錄頁
│       └── redemption_page.dart            # 點數兌換管理頁
├── test/                                   # 測試檔案
├── web/                                    # Web 平台設定檔
├── pubspec.yaml                            # 套件相依性設定
└── README.md                               # 專案說明文件

## 執行指令

> **前置需求：** 執行前請確認電腦已安裝 [Flutter SDK](https://docs.flutter.dev/get-started/install) 與 Chrome 瀏覽器。

在終端機依序執行以下指令：

```bash
flutter pub get
flutter test
flutter run -d chrome
```
