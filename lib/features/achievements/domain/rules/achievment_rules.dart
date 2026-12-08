import 'package:pet_care_simulator/features/achievements/domain/entities/achievment.dart';

class AchievementRules {
  const AchievementRules._();

  static const sahabatPertama = 'sahabat_pertama';
  static const dokterHewan = 'dokter_hewan';
  static const penjelajah = 'penjelajah';
  static const keluargaBesar = 'keluarga_besar';
  static const tumbuhDewasa = 'tumbuh_dewasa';
  static const juragan = 'juragan';

  static const List<Achievement> all = [
    Achievement(id: sahabatPertama, name: 'Sahabat Pertama', reward: 10),
    Achievement(id: dokterHewan, name: 'Dokter Hewan', reward: 15),
    Achievement(id: penjelajah, name: 'Penjelajah', reward: 30),
    Achievement(id: keluargaBesar, name: 'Keluarga Besar', reward: 50),
    Achievement(id: tumbuhDewasa, name: 'Tumbuh Dewasa', reward: 40),
    Achievement(id: juragan, name: 'Juragan', reward: 20),
  ];

  // Ambang (NFR-ARS-10: satu tempat)
  static const int familyPetCount = 3;
  static const int juraganBalance = 300;
  static const int penjelajahClaims = 3;
  static const String medicineItemId = 'obat'; // idealnya milik B/A, lihat catatan

  static String rewardTitle(String name) => 'Pencapaian: $name';
}