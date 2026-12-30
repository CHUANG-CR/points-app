import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/drink_shop.dart';
import '../providers/drink_points_provider.dart';

/// 頁面 3：消費集點紀錄頁（記錄每次消費金額與獲得點數）
class ConsumeRecordsPage extends StatelessWidget {
  const ConsumeRecordsPage({super.key});

  Future<void> _openAddConsumeSheet(BuildContext context) async {
    final shops = context.read<DrinkPointsProvider>().allShops;
    if (shops.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('請先在「集點店家」新增至少一間店家')),
      );
      return;
    }

    String selectedShopId = shops.first.id;
    int points = 1;
    final amountController = TextEditingController(text: '65');
    final noteController = TextEditingController();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final bottomInset = MediaQuery.of(ctx).viewInsets.bottom;
          return Padding(
            padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottomInset),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    '記一筆消費集點',
                    style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    '選擇店家',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: shops.map((DrinkShop shop) {
                      return ChoiceChip(
                        label: Text(shop.name),
                        selected: selectedShopId == shop.id,
                        onSelected: (_) =>
                            setModalState(() => selectedShopId = shop.id),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: amountController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: '消費金額 (NT\$)',
                      prefixIcon: Icon(Icons.payments_outlined),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        '本次獲得點數',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Row(
                        children: [
                          IconButton(
                            onPressed: points > 1
                                ? () => setModalState(() => points--)
                                : null,
                            icon: const Icon(Icons.remove_circle_outline),
                          ),
                          Text(
                            '$points 點',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          IconButton(
                            onPressed: points < 10
                                ? () => setModalState(() => points++)
                                : null,
                            icon: const Icon(Icons.add_circle_outline),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: noteController,
                    decoration: const InputDecoration(
                      labelText: '備註（選填）',
                      hintText: '例如：週三雙倍集點',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () {
                      final amount =
                          int.tryParse(amountController.text.trim()) ?? 0;
                      context.read<DrinkPointsProvider>().addConsumeRecord(
                            shopId: selectedShopId,
                            amount: amount,
                            points: points,
                            note: noteController.text,
                          );
                      Navigator.of(ctx).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('已記錄消費 NT\$ $amount（+$points 點）')),
                      );
                    },
                    icon: const Icon(Icons.check_rounded),
                    label: const Text('儲存集點紀錄'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );

    amountController.dispose();
    noteController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DrinkPointsProvider>();
    final records = provider.consumeRecords;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '消費集點紀錄',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add_consume_fab',
        onPressed: () => _openAddConsumeSheet(context),
        icon: const Icon(Icons.edit_note_rounded),
        label: const Text('記一筆集點'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
        children: [
          // 簡易消費與集點摘要
          Row(
            children: [
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('累積消費金額'),
                        const SizedBox(height: 4),
                        Text(
                          'NT\$ ${provider.totalSpent}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF8C5332),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('累積獲得點數'),
                        const SizedBox(height: 4),
                        Text(
                          '+${provider.totalEarnedPoints} 點',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF3E6B48),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            '消費集點明細（共 ${records.length} 筆）',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),

          if (records.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(child: Text('目前尚無消費集點紀錄')),
            )
          else
            ...records.map(
              (rec) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.green.withAlpha(30),
                    child: Text(
                      '+${rec.pointsDelta}',
                      style: TextStyle(
                        color: Colors.green.shade800,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(
                    rec.shopName,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('消費 NT\$ ${rec.amount}  •  ${rec.formattedTime}'),
                      if (rec.note.isNotEmpty) Text(rec.note),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
