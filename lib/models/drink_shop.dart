/// 飲品店家與集點卡資料模型
class DrinkShop {
  final String id;
  final String name;
  final String branch;
  final int currentPoints;
  final int goalPoints;
  final String rewardTitle;

  const DrinkShop({
    required this.id,
    required this.name,
    required this.branch,
    required this.currentPoints,
    required this.goalPoints,
    required this.rewardTitle,
  });

  /// 是否達到兌換門檻
  bool get isRedeemable => goalPoints > 0 && currentPoints >= goalPoints;

  /// 距離兌換還差幾點
  int get pointsNeeded =>
      currentPoints >= goalPoints ? 0 : goalPoints - currentPoints;

  /// 集點進度（0.0 ~ 1.0）
  double get progress =>
      goalPoints <= 0 ? 0.0 : (currentPoints / goalPoints).clamp(0.0, 1.0);

  DrinkShop copyWith({
    String? name,
    String? branch,
    int? currentPoints,
    int? goalPoints,
    String? rewardTitle,
  }) {
    return DrinkShop(
      id: id,
      name: name ?? this.name,
      branch: branch ?? this.branch,
      currentPoints: currentPoints ?? this.currentPoints,
      goalPoints: goalPoints ?? this.goalPoints,
      rewardTitle: rewardTitle ?? this.rewardTitle,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'branch': branch,
        'currentPoints': currentPoints,
        'goalPoints': goalPoints,
        'rewardTitle': rewardTitle,
      };

  factory DrinkShop.fromJson(Map<String, dynamic> json) => DrinkShop(
        id: json['id'] as String,
        name: json['name'] as String,
        branch: (json['branch'] as String?) ?? '',
        currentPoints: (json['currentPoints'] as num?)?.toInt() ?? 0,
        goalPoints: (json['goalPoints'] as num?)?.toInt() ?? 10,
        rewardTitle: (json['rewardTitle'] as String?) ?? '',
      );
}
