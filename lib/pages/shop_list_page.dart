import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/drink_shop.dart';
import '../providers/drink_points_provider.dart';
import 'add_shop_page.dart';

/// 頁面 1：飲品集點店家總覽頁
class ShopListPage extends StatelessWidget {
  final VoidCallback onJumpToRedemption;

  const ShopListPage({
    super.key,
    required this.onJumpToRedemption,
  });

  Future<void> _confirmDelete(BuildContext context, DrinkShop shop) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('刪除集點卡'),
        content: Text('確定要刪除「${shop.name}」的集點卡嗎？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('刪除'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      context.read<DrinkPointsProvider>().deleteShop(shop.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DrinkPointsProvider>();
    final shops = provider.allShops;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '飲品集點管家',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add_shop_fab',
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const AddShopPage()),
          );
        },
        icon: const Icon(Icons.add_business_rounded),
        label: const Text('新增店家'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
        children: [
          // 頂部 3 格總覽統計
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  label: '累積總點數',
                  value: '${provider.totalPoints} 點',
                  color: const Color(0xFF8C5332),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatCard(
                  label: '可兌換店家',
                  value: '${provider.redeemableCount} 間',
                  color: const Color(0xFF3E6B48),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatCard(
                  label: '集點卡數',
                  value: '${provider.shopCount} 張',
                  color: const Color(0xFFC2593F),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // 集點卡清單
          if (shops.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 48),
              child: Center(child: Text('目前沒有集點卡，請點右下角「新增店家」建立！')),
            )
          else
            ...shops.map(
              (shop) => _ShopStampCard(
                shop: shop,
                onJumpToRedemption: onJumpToRedemption,
                onDelete: () => _confirmDelete(context, shop),
              ),
            ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: color.withAlpha(24),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _ShopStampCard extends StatelessWidget {
  final DrinkShop shop;
  final VoidCallback onJumpToRedemption;
  final VoidCallback onDelete;

  const _ShopStampCard({
    required this.shop,
    required this.onJumpToRedemption,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final filledCount = shop.currentPoints.clamp(0, shop.goalPoints);

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 標題列：店名、分店、刪除按鈕
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: primary.withAlpha(28),
                  child: Icon(Icons.local_cafe_rounded, color: primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        shop.name,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (shop.branch.isNotEmpty)
                        Text(
                          shop.branch,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: '刪除店家',
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline_rounded, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // 點數進度與視覺化印章格
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '目前 ${shop.currentPoints} / ${shop.goalPoints} 點',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: primary,
                  ),
                ),
                Text(
                  shop.isRedeemable ? '已達兌換門檻！' : '再差 ${shop.pointsNeeded} 點',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: shop.isRedeemable ? Colors.green.shade700 : primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            if (shop.goalPoints <= 12)
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: List.generate(shop.goalPoints, (i) {
                  final filled = i < filledCount;
                  return Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: filled ? primary : primary.withAlpha(24),
                      border: Border.all(color: primary.withAlpha(110)),
                    ),
                    alignment: Alignment.center,
                    child: filled
                        ? const Icon(Icons.check, size: 16, color: Colors.white)
                        : Text(
                            '${i + 1}',
                            style: TextStyle(fontSize: 11, color: primary),
                          ),
                  );
                }),
              )
            else
              LinearProgressIndicator(value: shop.progress, minHeight: 8),

            const SizedBox(height: 10),
            Text(
              '滿點獎勵：${shop.rewardTitle}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (shop.isRedeemable) ...[
              const Divider(height: 20),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton.icon(
                  onPressed: onJumpToRedemption,
                  icon: const Icon(Icons.redeem_rounded, size: 18),
                  label: const Text('前往兌換'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
