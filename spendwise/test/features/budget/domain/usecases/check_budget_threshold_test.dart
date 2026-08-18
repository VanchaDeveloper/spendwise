import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spendwise/features/budget/domain/entities/budget.dart';
import 'package:spendwise/features/budget/domain/repositories/budget_repository.dart';
import 'package:spendwise/features/budget/domain/usecases/check_budget_threshold.dart';

class MockBudgetRepository extends Mock implements BudgetRepository {}

void main() {
  late CheckBudgetThreshold usecase;
  late MockBudgetRepository repository;

  setUp(() {
    repository = MockBudgetRepository();
    usecase = CheckBudgetThreshold(repository);
  });

  final month = DateTime(2026, 8, 1);

  test('does nothing when no budget has been set', () async {
    when(() => repository.getBudget()).thenAnswer((_) async => const Right(Budget(monthlyLimit: 0)));

    final result = await usecase(CheckBudgetThresholdParams(monthSpend: 1000, month: month));

    final alert = result.getOrElse(() => const BudgetAlertCheck.none());
    expect(alert.shouldAlert, isFalse);
    verifyNever(() => repository.getNotifiedThresholds());
  });

  test('alerts at 80% when that threshold has not been notified yet', () async {
    when(() => repository.getBudget())
        .thenAnswer((_) async => const Right(Budget(monthlyLimit: 1000)));
    when(() => repository.getNotifiedThresholds())
        .thenAnswer((_) async => Right(<String>{}));
    when(() => repository.markThresholdNotified(any())).thenAnswer((_) async => const Right(null));

    final result = await usecase(CheckBudgetThresholdParams(monthSpend: 850, month: month));

    final alert = result.getOrElse(() => const BudgetAlertCheck.none());
    expect(alert.shouldAlert, isTrue);
    expect(alert.thresholdPercent, 80);
    verify(() => repository.markThresholdNotified('2026-08-80')).called(1);
  });

  test('prefers the 100% alert over 80% when both are newly crossed', () async {
    when(() => repository.getBudget())
        .thenAnswer((_) async => const Right(Budget(monthlyLimit: 1000)));
    when(() => repository.getNotifiedThresholds())
        .thenAnswer((_) async => Right(<String>{}));
    when(() => repository.markThresholdNotified(any())).thenAnswer((_) async => const Right(null));

    final result = await usecase(CheckBudgetThresholdParams(monthSpend: 1200, month: month));

    final alert = result.getOrElse(() => const BudgetAlertCheck.none());
    expect(alert.thresholdPercent, 100);
  });

  test('does not re-alert a threshold that was already notified this month', () async {
    when(() => repository.getBudget())
        .thenAnswer((_) async => const Right(Budget(monthlyLimit: 1000)));
    when(() => repository.getNotifiedThresholds())
        .thenAnswer((_) async => const Right({'2026-08-80', '2026-08-100'}));

    final result = await usecase(CheckBudgetThresholdParams(monthSpend: 1200, month: month));

    final alert = result.getOrElse(() => const BudgetAlertCheck.none());
    expect(alert.shouldAlert, isFalse);
    verifyNever(() => repository.markThresholdNotified(any()));
  });
}
