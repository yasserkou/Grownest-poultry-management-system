abstract class Failure {
  final String message;
  const Failure(this.message);

  @override
  String toString() => '$runtimeType: $message';
}

class CacheFailure extends Failure {
  const CacheFailure([String message = 'Erreur de stockage local'])
      : super(message);
}

class AuthFailure extends Failure {
  const AuthFailure([String message = "Erreur d'authentification"])
      : super(message);
}

class ValidationFailure extends Failure {
  const ValidationFailure(String message) : super(message);
}

class UnknownFailure extends Failure {
  const UnknownFailure([String message = 'Une erreur inattendue est survenue'])
      : super(message);
}
