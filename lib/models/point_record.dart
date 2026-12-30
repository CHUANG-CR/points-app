/// 消費集點與點數兌換紀錄資料模型
class PointRecord {
  final String id;
  final String shopId;
  final String shopName;
  final bool isRedeem; // false = 消費集點，true = 點數兌換
  final int pointsDelta; // 正數為集點，負數為兌換扣點
  final int amount; // 消費金額（兌換紀錄為 0）
  final String note;
  final DateTime createdAt;

  const PointRecord({
    required this.id,
    required this.shopId,
    required this.shopName,
    required this.isRedeem,
    required this.pointsDelta,
    required this.amount,
    this.note = '',
    required this.createdAt,
  });

  /// 簡易日期時間格式（YYYY/MM/DD HH:mm）
  String get formattedTime {
    final y = createdAt.year.toString();
    final m = createdAt.month.toString().padLeft(2, '0');
    final d = createdAt.day.toString().padLeft(2, '0');
    final hh = createdAt.hour.toString().padLeft(2, '0');
    final mm = createdAt.minute.toString().padLeft(2, '0');
    return '$y/$m/$d $hh:$mm';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'shopId': shopId,
        'shopName': shopName,
        'isRedeem': isRedeem,
        'pointsDelta': pointsDelta,
        'amount': amount,
        'note': note,
        'createdAt': createdAt.toIso8601String(),
      };

  factory PointRecord.fromJson(Map<String, dynamic> json) => PointRecord(
        id: json['id'] as String,
        shopId: json['shopId'] as String,
        shopName: (json['shopName'] as String?) ?? '',
        isRedeem: (json['isRedeem'] as bool?) ?? false,
        pointsDelta: (json['pointsDelta'] as num?)?.toInt() ?? 0,
        amount: (json['amount'] as num?)?.toInt() ?? 0,
        note: (json['note'] as String?) ?? '',
        createdAt: DateTime.tryParse((json['createdAt'] as String?) ?? '') ??
            DateTime.now(),
      );
}
