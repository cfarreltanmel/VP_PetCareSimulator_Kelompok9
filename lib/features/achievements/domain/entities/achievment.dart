/// Satu pencapaian: definisi (id, nama, hadiah) plus status unlock.
/// Locked bila unlockedHour == null (UI-06).
class Achievement {
  const Achievement({
    required this.id,
    required this.name,
    required this.reward,
    this.unlockedHour,
  });

  final String id;
  final String name;
  final int reward;
  final int? unlockedHour;

  bool get isUnlocked => unlockedHour != null;

  Achievement copyWith({
    String? id,
    String? name,
    int? reward,
    int? unlockedHour,
  }) =>
      Achievement(
        id: id ?? this.id,
        name: name ?? this.name,
        reward: reward ?? this.reward,
        unlockedHour: unlockedHour ?? this.unlockedHour,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'reward': reward,
        'unlockedHour': unlockedHour,
      };

  factory Achievement.fromJson(Map<String, dynamic> json) => Achievement(
        id: json['id'] as String,
        name: json['name'] as String,
        reward: json['reward'] as int,
        unlockedHour: json['unlockedHour'] as int?,
      );
}