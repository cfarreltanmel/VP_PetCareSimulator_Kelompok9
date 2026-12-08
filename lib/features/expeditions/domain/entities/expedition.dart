class Expedition {
  const Expedition({
    required this.id,
    required this.petId,
    required this.destinationId,
    required this.destinationName,
    required this.startHour,
    required this.endHour,
  });

  final String id, petId, destinationId, destinationName;
  final int startHour, endHour;

  Expedition copyWith({
    String? id,
    String? petId,
    String? destinationId,
    String? destinationName,
    int? startHour,
    int? endHour,
  }) {
    return Expedition(
      id: id ?? this.id,
      petId: petId ?? this.petId,
      destinationId: destinationId ?? this.destinationId,
      destinationName: destinationName ?? this.destinationName,
      startHour: startHour ?? this.startHour,
      endHour: endHour ?? this.endHour,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'petId': petId,
        'destinationId': destinationId,
        'destinationName': destinationName,
        'startHour': startHour,
        'endHour': endHour,
      };

  factory Expedition.fromJson(Map<String, dynamic> json) => Expedition(
        id: json['id'] as String,
        petId: json['petId'] as String,
        destinationId: json['destinationId'] as String,
        destinationName: json['destinationName'] as String,
        startHour: json['startHour'] as int,
        endHour: json['endHour'] as int,
      );
}