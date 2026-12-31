import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/points_provider.dart';

/// 頁面 2：新增飲品店家集點卡表單頁
class AddShopPage extends StatefulWidget {
  const AddShopPage({super.key});

  @override
  State<AddShopPage> createState() => _AddShopPageState();
}

class _AddShopPageState extends State<AddShopPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _branchController = TextEditingController();
  final _goalController = TextEditingController(text: '10');
  final _initialPointsController = TextEditingController(text: '0');
  final _rewardController = TextEditingController(text: '免費兌換 50 元飲品 1 杯');

  @override
  void dispose() {
    _nameController.dispose();
    _branchController.dispose();
    _goalController.dispose();
    _initialPointsController.dispose();
    _rewardController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    context.read<PointsProvider>().addShop(
          name: _nameController.text,
          branch: _branchController.text,
          goalPoints: int.tryParse(_goalController.text.trim()) ?? 10,
          initialPoints:
              int.tryParse(_initialPointsController.text.trim()) ?? 0,
          rewardTitle: _rewardController.text,
        );

    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('已新增「${_nameController.text.trim()}」集點卡')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('新增飲品店家')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: '飲品店家名稱 *',
                hintText: '例如：五十嵐、路易莎、迷客夏',
                prefixIcon: Icon(Icons.storefront_rounded),
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? '請輸入店家名稱' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _branchController,
              decoration: const InputDecoration(
                labelText: '常去門市（選填）',
                hintText: '例如：南臺永康店',
                prefixIcon: Icon(Icons.location_on_outlined),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _goalController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: '集滿門檻點數 *',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) {
                      final n = int.tryParse((v ?? '').trim());
                      if (n == null || n < 1 || n > 50) return '請輸入 1~50';
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _initialPointsController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: '目前已集點數',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) {
                      final n = int.tryParse((v ?? '').trim());
                      if (n == null || n < 0) return '請輸入 0 以上整數';
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _rewardController,
              decoration: const InputDecoration(
                labelText: '滿點兌換獎勵 *',
                prefixIcon: Icon(Icons.card_giftcard_rounded),
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? '請輸入獎勵內容' : null,
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.check_rounded),
              label: const Text('建立集點卡'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
