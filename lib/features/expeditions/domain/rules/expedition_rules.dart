import 'package:pet_care_simulator/features/pets/domain/models/pet.dart';

class ExpeditionRules {
  const ExpeditionRules._();

  static const onExpedition = 'Sedang berekspedisi';
  static const mustBeHealthy = 'Peliharaan harus sehat dulu';
  static const mustKenyang = 'Peliharaan harus kenyang dulu';
  static const notEnoughEnergy = 'Energi kurang';
  static const claimFailed = 'Gagal mengambil hadiah, coba lagi';
  static const fullBagTitle = 'Hadiah (tas penuh)';
  static const noPetSelected = 'Pilih peliharaan dulu';
  static const loadFailed = 'Ekspedisi tidak bisa dimuat, coba lagi';

  static const int fullBagRefundPercent = 50; 
  static int fullBagRefund(int itemPrice) =>
      itemPrice * fullBagRefundPercent ~/ 100; 

  static String stageNeeded(PetStage s) => 'Butuh tahap ${s.label}';
  static String rewardTitle(String destinationName) =>
      'Hadiah ekspedisi $destinationName';
}