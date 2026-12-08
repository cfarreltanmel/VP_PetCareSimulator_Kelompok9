import 'package:pet_care_simulator/features/pets/domain/models/pet.dart';

class ExpeditionRules {
  const ExpeditionRules._();

  static const onExpedition = 'Sedang berekspedisi';
  static const mustBeHealthy = 'Peliharaan harus sehat dulu';
  static const notEnoughEnergy = 'Energi kurang';
  static const claimFailed = 'Gagal mengambil hadiah, coba lagi';
  static const fullBagTitle = 'Hadiah (tas penuh)';
  static const noPetSelected = 'Pilih peliharaan dulu';
  // Tidak ada di SRS; ganti sesuai kesepakatan grup.
  static const loadFailed = 'Ekspedisi tidak bisa dimuat, coba lagi';

  static const int fullBagRefundPercent = 50; // FR-EKS-05

  static int fullBagRefund(int itemPrice) =>
      itemPrice * fullBagRefundPercent ~/ 100; // dibulatkan ke bawah

  static String stageNeeded(PetStage s) => 'Butuh tahap ${s.label}';
  static String rewardTitle(String destinationName) =>
      'Hadiah ekspedisi $destinationName';
}