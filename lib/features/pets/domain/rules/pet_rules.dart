class PetRules {
  const PetRules._();

  static const int minStat = 0;
  static const int maxStat = 100;

  static const int initialHunger = 20;
  static const int initialHappiness = 80;
  static const int initialEnergy = 80;
  static const int initialAge = 0;
  static const int initialCarePoints = 0;
  static const int initialSickHours = 0;

  static const int maxPets = 3;
  static const int minNameLength = 1;
  static const int maxNameLength = 12;
  static const int adoptCost = 150;

  static const int sickHungerThreshold = 80;
  static const int sickHappinessThreshold = 10;
  static const int hungryHungerThreshold = 50;
  static const int tiredEnergyThreshold = 20;

  static const int teenMinAge = 24;
  static const int adultMinAge = 72;
  static const int adultMinCarePoints = 30;
  static const int babyPlayCoins = 3;
  static const int teenPlayCoins = 5;
  static const int adultPlayCoins = 8;

  static const int carePointsPerAction = 1;
  static const int playHappinessGain = 15;
  static const int playHappinessGainWithBola = 25;
  static const int playEnergyDelta = -10;
  static const int playHungerDelta = 5;
  static const int playMinEnergy = 15;
  static const String playTransactionDescription = 'Main';
  static const int sleepMaxEnergy = 90;
  static const int foodMinHunger = 10;
  static const int runawaySickHours = 24;

  static const String biskuitId = 'biskuit';
  static const String ikanId = 'ikan';
  static const String obatId = 'obat';
  static const String vitaminId = 'vitamin';
  static const String bolaId = 'bola';

  static const int biskuitHungerDelta = -15;
  static const int ikanHungerDelta = -35;
  static const int obatHungerDelta = -30;
  static const int obatHappinessDelta = 30;
  static const int vitaminEnergyDelta = 40;

  static const String msgOnExpedition = 'Sedang berekspedisi';
  static const String msgSickPlay = 'Sedang sakit';
  static const String msgTooTired = 'Terlalu lelah';
  static const String msgNotSleepy = 'Belum mengantuk';
  static const String msgOutOfStock = 'Barang habis';
  static const String msgSickFeedNeedsMedicine = 'Sedang sakit, beri Obat dulu';
  static const String msgNotSick = 'Tidak sedang sakit';
  static const String msgStillFull = 'Masih kenyang';
  static const String msgVitaminAlreadyTaken = 'Sudah minum vitamin hari ini';
  static const String msgMaxPets = 'Maksimal 3 peliharaan';
  static const String msgNeedTeenPet = 'Butuh peliharaan Remaja';
  static const String msgInsufficientCoins = 'Koin tidak cukup';
  static const String msgInvalidNameLength =
      'Nama peliharaan harus 1-12 karakter';
  static const String msgDuplicateName = 'Nama peliharaan sudah digunakan';

  static String adoptDescription(String name) => 'Adopsi $name';

  static String runawayMessage(String name) =>
      '$name kabur karena tidak dirawat';

  static int clampStat(int value) => value.clamp(minStat, maxStat);
}
