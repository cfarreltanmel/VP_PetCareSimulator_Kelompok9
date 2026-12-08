class ExpeditionUnavailableException implements Exception {
  const ExpeditionUnavailableException();
}

class RewardFailedException implements Exception {
  const RewardFailedException();
}
class ExpeditionRejectedException implements Exception {
  const ExpeditionRejectedException(this.message);
  final String message;
}