import 'package:equatable/equatable.dart';

/// Base class for all failures the domain layer can return.
///
/// Failures are the domain-layer representation of anything that can go
/// wrong. They deliberately carry no stack traces or platform-specific
/// types, so the presentation layer never has to know *how* something
/// failed - only what happened and what to tell the user.
abstract class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

/// Something went wrong reading from or writing to local storage.
class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Something went wrong while saving your data.']);
}

/// The input provided by the user (or caller) was not valid.
class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

/// A requested resource (e.g. an expense id) could not be found.
class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'We could not find what you were looking for.']);
}

/// Catch-all for anything unexpected.
class UnexpectedFailure extends Failure {
  const UnexpectedFailure([super.message = 'Something unexpected happened.']);
}
