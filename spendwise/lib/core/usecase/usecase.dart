import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:spendwise/core/error/failures.dart';

/// Contract every use case implements.
///
/// [Type] is what the use case returns on success, [Params] is what it
/// needs to run. A use case is a single, named unit of business logic
/// ("add an expense", "get this month's summary") - never a general
/// purpose service.
abstract class UseCase<Type, Params> {
  Future<Either<Failure, Type>> call(Params params);
}

/// Marker for use cases that take no parameters.
class NoParams extends Equatable {
  const NoParams();

  @override
  List<Object?> get props => [];
}
