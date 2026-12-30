# 飲品集點管家（Drink Points App 精簡基礎版）

以 **Flutter + Provider** 實作的「飲品店家集點卡管理、消費集點紀錄與點數兌換管理」應用程式，結構單純、好閱讀、好修改也方便錄影講解。

## 系統架構（共 9 個主要程式檔、4 個差異化頁面）

1. **狀態管理與本機存檔（單一 `ChangeNotifierProvider` + `SharedPreferences`）**：
   - `lib/providers/drink_points_provider.dart`：統一管理飲品店家集點卡、點數進度、消費集點紀錄與點數兌換扣點，透過 `notifyListeners()` 即時同步所有頁面，並自動以 JSON 存入本機 `SharedPreferences`，重開 App 資料不遺失。
2. **4 個差異化頁面**：
   - `lib/pages/shop_list_page.dart`：**集點店家總覽頁**（總點數／可兌換／集點卡數統計、圓形印章集點卡、刪除店家與達標前往兌換）
   - `lib/pages/add_shop_page.dart`：**新增飲品店家表單頁**（填寫店名、門市、集滿門檻、目前點數與滿點獎勵）
   - `lib/pages/consume_records_page.dart`：**消費集點紀錄頁**（累積消費金額與點數統計、消費時間軸明細、新增消費集點彈窗）
   - `lib/pages/redemption_page.dart`：**點數兌換管理頁**（`點數兌換` / `兌換歷史` 雙分頁，含一鍵兌換扣點確認與集點中進度條）

## 執行指令

```powershell
cd "C:\Users\STUST\Downloads\期末專案\drink_points_app"
flutter pub get
flutter test
flutter run -d chrome
```
