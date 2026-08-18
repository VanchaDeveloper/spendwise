import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spendwise/core/error/failures.dart';
import 'package:spendwise/features/budget/domain/repositories/budget_repository.dart';
import 'package:spendwise/features/budget/domain/usecases/set_budget.dart';

class MockBudgetRepository extends Mock implements BudgetRepository {}

void main() {
  late SetBudget usecase;
  late MockBudgetRepository repository;

  setUp(() {
    repository = MockBudgetRepository();
    usecase = SetBudget(repository);
  });

  test('delegates to the repository for a positive amount', () async {
    when(() => repository.setBudget(5000)).thenAnswer((_) async => const Right(null));

    final result = await usecase(5000);

    expect(result, const Right<Failure, void>(null));
    verify(() => repository.setBudget(5000)).called(1);
  });

  test('rejects a zero or negative amount without touching the repository', () async {
    final result = await usecase(0);

    expect(result, isA<Left<Failure, void>>());
    verifyNever(() => repository.setBudget(any()));
  });
}
