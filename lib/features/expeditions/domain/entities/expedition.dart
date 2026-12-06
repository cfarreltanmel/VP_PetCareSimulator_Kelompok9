class Expedition {
  Expedition({
    required this.id,
    required this.name,
    required this.hours,
    required this.minEnergy,
    required this.energyCost,
    required this.minStage,
    required this.coinMin,
    required this.coinMax,
  });

  String id;
  String name;
  int hours;
  int minEnergy;
  int energyCost;
  String minStage;
  int coinMin;
  int coinMax;

}
