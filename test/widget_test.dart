import 'package:drink_points_app/main.dart';
import 'package:drink_points_app/providers/drink_points_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('DrinkPointsProvider 狀態管理與本機存檔測試', () {
    test('新增消費集點與點數兌換可正確更新點數與歷史紀錄', () {
      final provider = DrinkPointsProvider();
      final initialRecords = provider.consumeRecords.length;

      provider.addConsumeRecord(
        shopId: 'shop_2',
        amount: 85,
        points: 1,
        note: '測試消費',
      );
      expect(provider.consumeRecords.length, initialRecords + 1);
      final shop2 = provider.allShops.firstWhere((s) => s.id == 'shop_2');
      expect(shop2.currentPoints, 8);
      expect(shop2.isRedeemable, true);

      final ok = provider.redeemReward('shop_2', note: '測試兌換');
      expect(ok, true);
      final afterRedeem = provider.allShops.firstWhere((s) => s.id == 'shop_2');
      expect(afterRedeem.currentPoints, 0);
      expect(provider.redeemRecords.first.pointsDelta, -8);
    });

    test('新增店家與集點紀錄可透過 SharedPreferences 持久化還原', () async {
      final provider1 = DrinkPointsProvider();
      provider1.addShop(
        name: '測試茶屋',
        branch: '永康店',
        goalPoints: 5,
        initialPoints: 2,
        rewardTitle: '折抵 30 元',
      );
      // 等待非同步寫入完成
      await Future<void>.delayed(const Duration(milliseconds: 50));

      final provider2 = DrinkPointsProvider();
      await provider2.loadFromStorage();
      expect(provider2.allShops.any((s) => s.name == '測試茶屋'), true);
    });
  });

  testWidgets('App 啟動後可正常切換三大主要頁籤', (WidgetTester tester) async {
    await tester.pumpWidget(const DrinkPointsApp());
    await tester.pumpAndSettle();

    expect(find.text('飲品集點管家'), findsOneWidget);
    expect(find.text('沐光茶行'), findsOneWidget);

    await tester.tap(find.text('消費集點'));
    await tester.pumpAndSettle();
    expect(find.text('消費集點紀錄'), findsOneWidget);

    await tester.tap(find.text('點數兌換'));
    await tester.pumpAndSettle();
    expect(find.text('點數兌換管理'), findsOneWidget);
  });
}
