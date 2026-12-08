class PendingReward {
  const PendingReward({
    required this.id,
    required this.expeditionId,
    required this.destinationId,
    required this.destinationName,
  });

  final String id;
  final String expeditionId;
  final String destinationId;
  final String destinationName;

  PendingReward copyWith({
    String? id,
    String? expeditionId,
    String? destinationId,
    String? destinationName,
  }) =>
      PendingReward(
        id: id ?? this.id,
        expeditionId: expeditionId ?? this.expeditionId,
        destinationId: destinationId ?? this.destinationId,
        destinationName: destinationName ?? this.destinationName,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'expeditionId': expeditionId,
        'destinationId': destinationId,
        'destinationName': destinationName,
      };

  factory PendingReward.fromJson(Map<String, dynamic> json) => PendingReward(
        id: json['id'] as String,
        expeditionId: json['expeditionId'] as String,
        destinationId: json['destinationId'] as String,
        destinationName: json['destinationName'] as String,
      );
}