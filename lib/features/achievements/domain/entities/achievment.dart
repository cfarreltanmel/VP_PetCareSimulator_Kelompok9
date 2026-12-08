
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

}