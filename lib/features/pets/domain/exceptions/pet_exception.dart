class PetException implements Exception {
  const PetException(this.message);

  final String message;

  @override
  String toString() => message;
}
