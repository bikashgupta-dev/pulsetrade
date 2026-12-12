import 'package:equatable/equatable.dart';

/// Base failure type for domain and data-layer error reporting.
sealed class AppFailure extends Equatable {
  const AppFailure({
    required this.message,
    this.code,
    this.cause,
  });

  final String message;
  final String? code;
  final Object? cause;

  @override
  List<Object?> get props => [message, code, cause];
}

/// Failure triggered by connectivity, stream, or remote transport errors.
final class NetworkFailure extends AppFailure {
  const NetworkFailure({
    required super.message,
    super.code,
    super.cause,
  });
}

/// Failure triggered when reading from or writing to local persistence.
final class CacheFailure extends AppFailure {
  const CacheFailure({
    required super.message,
    super.code,
    super.cause,
  });
}

/// Failure triggered by invalid user input or domain invariant violations.
final class ValidationFailure extends AppFailure {
  const ValidationFailure({
    required super.message,
    super.code,
    super.cause,
  });
}

/// Failure triggered when a requested market pair, alert, or record is absent.
final class NotFoundFailure extends AppFailure {
  const NotFoundFailure({
    required super.message,
    super.code,
    super.cause,
  });
}

/// Fallback failure for unexpected runtime exceptions.
final class UnexpectedFailure extends AppFailure {
  const UnexpectedFailure({
    required super.message,
    super.code,
    super.cause,
  });
}
