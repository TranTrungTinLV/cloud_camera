import 'package:equatable/equatable.dart';

/// Base failure class for domain layer errors
/// All specific failures should extend this class
abstract class Failure extends Equatable {
  final String message;

  const Failure({required this.message});

  @override
  List<Object> get props => [message];
}

/// Server related failures
class ServerFailure extends Failure {
  const ServerFailure({required super.message});
}

/// Network connectivity failures
class NetworkFailure extends Failure {
  const NetworkFailure({required super.message});
}

/// Authentication related failures
class AuthFailure extends Failure {
  const AuthFailure({required super.message});
}

/// Cache related failures (local storage)
class CacheFailure extends Failure {
  const CacheFailure({required super.message});
}

/// Validation failures for input data
class ValidationFailure extends Failure {
  const ValidationFailure({required super.message});
}
