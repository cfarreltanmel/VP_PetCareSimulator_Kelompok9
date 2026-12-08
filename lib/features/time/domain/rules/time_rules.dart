class TimeRules {
  const TimeRules._();

  static const int initialHour = 0;
  static const int hoursPerDay = 24;
  static const int skipHours = 1;
  static const int sleepHours = 3;

  static const int allowanceIntervalHours = 24;
  static const int allowanceCoins = 20;
  static const String allowanceDescription = 'Uang saku';

  static const int homeHungerDelta = 10;
  static const int homeHappinessDelta = -5;
  static const int homeEnergyDelta = -5;

  static const int sleepEnergyDelta = 20;
  static const int sleepHungerDelta = 5;
  static const int sleepHappinessDelta = 0;

  static const int expeditionHungerDelta = 5;
  static const int hourlyAgeDelta = 1;

  /// Day n = Hour 24(n - 1) to 24n - 1 (SRS §1.3).
  static int dayOf(int hour) => (hour ~/ hoursPerDay) + 1;

  /// Allowance triggers at Hour 24, 48, 72, ... (FR-WKT-04).
  static bool isAllowanceHour(int hour) =>
      hour > 0 && hour % allowanceIntervalHours == 0;
}
