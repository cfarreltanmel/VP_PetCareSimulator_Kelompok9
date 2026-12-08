import 'package:pet_care_simulator/features/achievements/domain/entities/achievment.dart';
abstract class AchievementRepository {
  /// Keenam achievement dengan status terkini (urutan tetap).
  List<Achievement> get achievements;

  Stream<List<Achievement>> watchAchievements();

  /// Event satu kali tiap achievement BARU terbuka, untuk banner UI-07.
  Stream<Achievement> watchUnlocked();

  /// Membuka achievement. Mengembalikan achievement-nya bila baru terbuka,
  /// `null` bila sudah terbuka sebelumnya (FR-PCP-01).
  Future<Achievement?> unlock(String id, int hour);
}