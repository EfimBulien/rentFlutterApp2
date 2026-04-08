abstract class Failure {
  final String message;
  Failure({required this.message});
}

class AuthFailure extends Failure {
  AuthFailure({required super.message});
}

class ServerFailure extends Failure {
  ServerFailure({required super.message});
}

class CacheFailure extends Failure {
  CacheFailure({required super.message});
}

class ValidationFailure extends Failure {
  ValidationFailure({required super.message});
}

class UnknownFailure extends Failure {
  UnknownFailure({required super.message});
}
