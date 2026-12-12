import 'package:equatable/equatable.dart';
import 'package:pulsetrade/core/error/app_failure.dart';

/// Functional outcome wrapper representing either a [Success] value or a [FailureResult].
sealed class Result<T> extends Equatable {
  const Result();

  bool get isSuccess => this is Success<T>;
  bool get isFailure => this is FailureResult<T>;

  T? get valueOrNull => switch (this) {
        Success<T>(:final value) => value,
        FailureResult<T>() => null,
      };

  AppFailure? get failureOrNull => switch (this) {
        Success<T>() => null,
        FailureResult<T>(:final failure) => failure,
      };

  R fold<R>({
    required R Function(AppFailure failure) onFailure,
    required R Function(T value) onSuccess,
  }) =>
      switch (this) {
        Success<T>(:final value) => onSuccess(value),
        FailureResult<T>(:final failure) => onFailure(failure),
      };

  Result<R> map<R>(R Function(T value) transform) => switch (this) {
        Success<T>(:final value) => Success<R>(transform(value)),
        FailureResult<T>(:final failure) => FailureResult<R>(failure),
      };

  Result<R> flatMap<R>(Result<R> Function(T value) transform) => switch (this) {
        Success<T>(:final value) => transform(value),
        FailureResult<T>(:final failure) => FailureResult<R>(failure),
      };
}

/// Successful outcome carrying [value].
final class Success<T> extends Result<T> {
  const Success(this.value);

  final T value;

  @override
  List<Object?> get props => [value];
}

/// Failed outcome carrying an [AppFailure].
final class FailureResult<T> extends Result<T> {
  const FailureResult(this.failure);

  final AppFailure failure;

  @override
  List<Object?> get props => [failure];
}
