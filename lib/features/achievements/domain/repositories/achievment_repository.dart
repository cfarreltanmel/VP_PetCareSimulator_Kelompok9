import 'package:pet_care_simulator/features/achievements/domain/entities/achievment.dart';
abstract class AchievementRepository {
  List<Achievement> get achievements;

  Stream<List<Achievement>> watchAchievements();

  Stream<Achievement> watchUnlocked();

  Future<Achievement?> unlock(String id, int hour);
}