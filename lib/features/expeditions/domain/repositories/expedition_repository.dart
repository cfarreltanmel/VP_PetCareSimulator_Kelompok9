abstract class ExpeditionRepository {
  bool isPetOnExpedition(String petId);

  int? activeEndHourForPet(String petId);

  Stream<void> watchExpeditions();

  Future<void> completeFinishedExpeditions(int currentHour);
}
