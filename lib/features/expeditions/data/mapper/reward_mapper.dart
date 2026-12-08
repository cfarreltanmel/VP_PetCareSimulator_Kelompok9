import 'package:pet_care_simulator/features/expeditions/domain/entities/reward.dart';

class RewardMapper {
  static Reward fromMap(Map<String, dynamic> map) {
    return Reward(
      coins: map['coins'] as int,
      itemId: map['item'] as String?, 
    );
  }
}