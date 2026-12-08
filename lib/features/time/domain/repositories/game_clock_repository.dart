import '../rules/time_rules.dart';

abstract class GameClockRepository {
  int get currentHour;

  int get currentDay => TimeRules.dayOf(currentHour);

  Stream<int> watchHour();

  Future<void> incrementHour();
}
