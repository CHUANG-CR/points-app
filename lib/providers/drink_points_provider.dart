import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/drink_shop.dart';
import '../models/point_record.dart';

/// 集中管理所有「集點店家、消費集點、點數兌換」狀態與本機存檔的 Provider
class DrinkPointsProvider extends ChangeNotifier {
  static const String _shopsKey = 'drink_points_shops_v2';
  static const String _recordsKey = 'drink_points_records_v2';

  List<DrinkShop> _shops = _defaultShops();
  List<PointRecord> _records = _defaultRecords();

  /// 所有飲品店家集點卡
  List<DrinkShop> get allShops => List<DrinkShop>.unmodifiable(_shops);

  /// 已達門檻、可立即兌換的店家
  List<DrinkShop> get redeemableShops =>
      _shops.where((s) => s.isRedeemable).toList();

  /// 尚在集點中的店家
  List<DrinkShop> get collectingShops =>
      _shops.where((s) => !s.isRedeemable).toList();

  /// 所有消費集點紀錄
  List<PointRecord> get consumeRecords =>
      _records.where((r) => !r.isRedeem).toList();

  /// 所有點數兌換歷史紀錄
  List<PointRecord> get redeemRecords =>
      _records.where((r) => r.isRedeem).toList();

  /// 摘要統計數值
  int get totalPoints => _shops.fold(0, (sum, s) => sum + s.currentPoints);
  int get redeemableCount => redeemableShops.length;
  int get shopCount => _shops.length;
  int get totalSpent => consumeRecords.fold(0, (sum, r) => sum + r.amount);
  int get totalEarnedPoints =>
      consumeRecords.fold(0, (sum, r) => sum + r.pointsDelta);

  /// 從本機端 SharedPreferences 載入既有存檔
  Future<void> loadFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final shopsRaw = prefs.getString(_shopsKey);
      final recordsRaw = prefs.getString(_recordsKey);

      if (shopsRaw != null) {
        final list = jsonDecode(shopsRaw) as List<dynamic>;
        _shops = list
            .map((e) => DrinkShop.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      if (recordsRaw != null) {
        final list = jsonDecode(recordsRaw) as List<dynamic>;
        _records = list
            .map((e) => PointRecord.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      notifyListeners();
    } catch (_) {
      // 忽略讀取失敗，保留預設資料
    }
  }

  /// 將目前的店家與紀錄寫入本機端 SharedPreferences
  Future<void> _saveToStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _shopsKey,
        jsonEncode(_shops.map((s) => s.toJson()).toList()),
      );
      await prefs.setString(
        _recordsKey,
        jsonEncode(_records.map((r) => r.toJson()).toList()),
      );
    } catch (_) {
      // 忽略寫入例外
    }
  }

  /// 新增飲品店家集點卡
  void addShop({
    required String name,
    required String branch,
    required int goalPoints,
    required int initialPoints,
    required String rewardTitle,
  }) {
    _shops.add(
      DrinkShop(
        id: 'shop_${DateTime.now().microsecondsSinceEpoch}',
        name: name.trim(),
        branch: branch.trim(),
        currentPoints: initialPoints,
        goalPoints: goalPoints,
        rewardTitle: rewardTitle.trim(),
      ),
    );
    notifyListeners();
    _saveToStorage();
  }

  /// 刪除店家集點卡
  void deleteShop(String shopId) {
    _shops.removeWhere((s) => s.id == shopId);
    notifyListeners();
    _saveToStorage();
  }

  /// 新增消費集點紀錄，並同步累加該店家點數
  void addConsumeRecord({
    required String shopId,
    required int amount,
    required int points,
    String note = '',
  }) {
    final index = _shops.indexWhere((s) => s.id == shopId);
    if (index == -1 || points <= 0) return;

    final shop = _shops[index];
    _shops[index] = shop.copyWith(currentPoints: shop.currentPoints + points);

    _records.insert(
      0,
      PointRecord(
        id: 'rec_${DateTime.now().microsecondsSinceEpoch}',
        shopId: shop.id,
        shopName: shop.name,
        isRedeem: false,
        pointsDelta: points,
        amount: amount,
        note: note.trim(),
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
    _saveToStorage();
  }

  /// 執行點數兌換：扣除該店門檻點數，並寫入一筆兌換紀錄
  bool redeemReward(String shopId, {String note = ''}) {
    final index = _shops.indexWhere((s) => s.id == shopId);
    if (index == -1) return false;

    final shop = _shops[index];
    if (!shop.isRedeemable) return false;

    _shops[index] = shop.copyWith(
      currentPoints: shop.currentPoints - shop.goalPoints,
    );

    final detail = note.trim().isEmpty
        ? '兌換獎勵：${shop.rewardTitle}'
        : '兌換獎勵：${shop.rewardTitle}（${note.trim()}）';

    _records.insert(
      0,
      PointRecord(
        id: 'red_${DateTime.now().microsecondsSinceEpoch}',
        shopId: shop.id,
        shopName: shop.name,
        isRedeem: true,
        pointsDelta: -shop.goalPoints,
        amount: 0,
        note: detail,
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
    _saveToStorage();
    return true;
  }

  /// 預設示範店家（學生可直接修改這裡換成自己常去的飲品店）
  static List<DrinkShop> _defaultShops() => [
        const DrinkShop(
          id: 'shop_1',
          name: '沐光茶行',
          branch: '南臺永康店',
          currentPoints: 10,
          goalPoints: 10,
          rewardTitle: '免費兌換 55 元原茶 1 杯',
        ),
        const DrinkShop(
          id: 'shop_2',
          name: '日青咖啡',
          branch: '校門轉角門市',
          currentPoints: 7,
          goalPoints: 8,
          rewardTitle: '美式或拿鐵折抵 60 元',
        ),
        const DrinkShop(
          id: 'shop_3',
          name: '拾果鮮萃站',
          branch: '中華路二段店',
          currentPoints: 4,
          goalPoints: 10,
          rewardTitle: '鮮果飲品折抵 50 元',
        ),
      ];

  static List<PointRecord> _defaultRecords() => [
        PointRecord(
          id: 'rec_1',
          shopId: 'shop_1',
          shopName: '沐光茶行',
          isRedeem: false,
          pointsDelta: 2,
          amount: 95,
          note: '週三會員雙倍點數',
          createdAt: DateTime.now().subtract(const Duration(hours: 4)),
        ),
        PointRecord(
          id: 'rec_2',
          shopId: 'shop_2',
          shopName: '日青咖啡',
          isRedeem: false,
          pointsDelta: 1,
          amount: 110,
          note: '早課前消費集點',
          createdAt: DateTime.now().subtract(const Duration(days: 1)),
        ),
        PointRecord(
          id: 'rec_3',
          shopId: 'shop_1',
          shopName: '沐光茶行',
          isRedeem: true,
          pointsDelta: -10,
          amount: 0,
          note: '兌換獎勵：免費兌換 55 元原茶 1 杯',
          createdAt: DateTime.now().subtract(const Duration(days: 5)),
        ),
      ];
}
