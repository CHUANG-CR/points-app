import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/drink_points_provider.dart';
import 'consume_records_page.dart';
import 'redemption_page.dart';
import 'shop_list_page.dart';

/// 主導覽外殼：以底部導覽列切換三大核心頁籤（加上「新增店家頁」共 4 頁）
class HomeShellPage extends StatefulWidget {
  const HomeShellPage({super.key});

  @override
  State<HomeShellPage> createState() => _HomeShellPageState();
}

class _HomeShellPageState extends State<HomeShellPage> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final redeemableCount = context.watch<DrinkPointsProvider>().redeemableCount;

    final pages = [
      ShopListPage(
        onJumpToRedemption: () => setState(() => _currentIndex = 2),
      ),
      const ConsumeRecordsPage(),
      const RedemptionPage(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront_rounded),
            label: '集點店家',
          ),
          const NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long_rounded),
            label: '消費集點',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: redeemableCount > 0,
              label: Text('$redeemableCount'),
              child: const Icon(Icons.redeem_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: redeemableCount > 0,
              label: Text('$redeemableCount'),
              child: const Icon(Icons.redeem_rounded),
            ),
            label: '點數兌換',
          ),
        ],
      ),
    );
  }
}
