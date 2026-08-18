# SpendWise

A personal expense tracker built with Flutter, structured around Clean Architecture and BLoC state management.

## Architecture

There are two feature modules, each split into three layers that depend only inward:

```
lib/features/expenses/
├── domain/           # Entities, repository contract, use cases — pure Dart, no Flutter imports
│   ├── entities/      #   Expense, ExpenseSummary, RecurringExpense, SpendingInsight
│   ├── repositories/
│   └── usecases/       #   Add/Update/Delete/GetAll, GetExpenseSummary,
│                        #   DetectRecurringExpenses, GetSpendingInsight
├── data/              # Repository implementation, model, local data source (JSON file)
└── presentation/      # Bloc, pages, widgets

lib/features/budget/
├── domain/           # Budget, BudgetAlertCheck, BudgetRepository, GetBudget/SetBudget/CheckBudgetThreshold
├── data/              # Repository implementation, local data source (shared_preferences)
└── presentation/      # BudgetCubit, BudgetSettingsPage
```

`lib/core/` holds cross-cutting concerns shared by every feature: DI setup (`get_it`), routing (`go_router`), theming, error types, formatting utilities, and a `NotificationService` abstraction.

**Why it's laid out this way:**

- The domain layer never imports Flutter or a storage package — it can be unit tested with no widgets, no real I/O, nothing beyond `mocktail`.
- `ExpenseRepository` and `BudgetRepository` are interfaces in `domain/`, implemented in `data/`. Each bloc/cubit depends on use cases, which depend on the interface — never the concrete implementation. Swapping local JSON storage for Drift, Isar, or a remote API later means writing a new implementation of that interface without touching domain or presentation code.
- Errors cross layer boundaries as typed `Failure`s via `dartz`'s `Either`, never as thrown exceptions — the UI always knows what _kind_ of thing to show, and never has to catch an arbitrary exception it wasn't expecting.
- Use cases are single-purpose (`AddExpense`, `GetExpenseSummary`, `CheckBudgetThreshold`, ...) rather than one fat `ExpenseService` — each is independently testable and its name says exactly what it does.
- `budget` doesn't depend on `expenses` at the domain level — `CheckBudgetThreshold` takes a plain `monthSpend` number, not a list of `Expense`s. The only place the two features meet is in `ExpenseBloc`, which orchestrates both — a presentation-layer concern, not a domain one.
- Platform integration (`flutter_local_notifications`) sits behind a `NotificationService` interface in `core/`, so the budget-alert _decision_ (`CheckBudgetThreshold`) is fully unit-testable without ever touching a platform channel.

## Stack

| Concern              | Package                                                                 |
| -------------------- | ----------------------------------------------------------------------- |
| State management     | `flutter_bloc` (expenses) + `Cubit` (budget settings)                   |
| Dependency injection | `get_it`                                                                |
| Navigation           | `go_router`                                                             |
| Error handling       | `dartz` (`Either<Failure, T>`)                                          |
| Local persistence    | `path_provider` + a JSON file (expenses), `shared_preferences` (budget) |
| Notifications        | `flutter_local_notifications`, behind a `NotificationService` interface |
| Charts               | `fl_chart`                                                              |
| Loading states       | `shimmer`                                                               |
| Motion               | `flutter_animate`                                                       |
| Testing              | `flutter_test`, `mocktail`                                              |

## Getting started

This project contains the Dart source (`lib/`, `test/`) plus `pubspec.yaml` and `analysis_options.yaml` — not the native `android/`/`ios`/`web` scaffolding, since that's machine-generated per environment.

```bash
# 1. Scaffold a fresh Flutter project (generates android/ios/web/etc.)
flutter create spendwise
cd spendwise

# 2. Copy lib/, test/, pubspec.yaml and analysis_options.yaml from this
#    delivery into the new project, overwriting the generated versions

# 3. Fetch packages
flutter pub get

# 4. Run
flutter run
```

## Tests

```bash
flutter test
```

Two layers of tests, each mocking one layer down with `mocktail`:

- **Unit tests** — `test/features/expenses/domain/usecases/` mocks `ExpenseRepository` and exercises use cases directly (including the recurring-detector and spending-insight algorithms); `test/features/budget/domain/usecases/` mocks `BudgetRepository` and covers threshold escalation and dedup. No widgets, no storage, no Flutter binding required.
- **Widget tests** — `test/features/expenses/presentation/pages/` mock all nine use cases plus `NotificationService`, wire them into a real `ExpenseBloc`, and pump the actual `HomePage` / `AddEditExpensePage` widgets against it inside a minimal `GoRouter`. These cover the core flows: the expense list rendering and empty state, swipe-to-delete dispatching the right event, the budget progress bar appearing once a limit is set, form validation blocking a bad submission, and a valid add/edit correctly calling the use case and popping the route.

`BudgetSettingsPage` and `SubscriptionsPage` don't have dedicated widget tests yet — the logic each depends on (`CheckBudgetThreshold`, `DetectRecurringExpenses`) is unit tested, but the screens themselves are only exercised indirectly. A reasonable next addition if this needs to be airtight.

## Features

- Add, edit, and delete expenses with title, amount, category, date, and an optional note
- Swipe-to-delete on the home list
- Monthly spending summary card + category breakdown pie chart
- Form validation (title required, amount must be > 0) enforced at the use-case level, not just the UI
- Offline-first — everything is stored locally (JSON file for expenses, `shared_preferences` for the budget setting), no backend required
- Shimmer loading skeletons and staggered list-entrance / fade transitions (`flutter_animate`)
- **Recurring subscription detector** — groups past expenses by title, flags ones with a similar amount showing up roughly every month (`DetectRecurringExpenses`), listed on the Subscriptions screen with a next-expected-date estimate
- **Spending insight** — a one-line comparison of this month's spend against the trailing 3-month average, called out per category when one stands out (`GetSpendingInsight`), shown as a banner on the home screen
- **Budget & threshold alerts** — set a monthly limit (`BudgetSettingsPage`); a progress bar tracks it on the home screen, and a local notification fires once when you cross 80% and once at 100% (`CheckBudgetThreshold`, deduped per month so it doesn't repeat on every reload)

### Native setup needed for notifications

This delivery is Dart source only (`lib/`, `test/`) — the `android/`/`ios/` folders come from `flutter create` and aren't included, so there's no native manifest to check here. Once you've scaffolded the project:

- **Android**: `flutter_local_notifications` uses the default `@mipmap/ic_launcher` icon that `flutter create` already provides — nothing extra to add. On Android 13+ a runtime notification permission is required; `LocalNotificationService.initialize()` requests it, wrapped in a try/catch since older versions don't expose that call.
- **iOS**: no extra `Info.plist` entries are required for local (non-scheduled) notifications.
- This is the one part of the app I can't fully verify without a real build — the Dart-side API (`FlutterLocalNotificationsPlugin`, `AndroidNotificationDetails`, etc.) has been stable for a long time, but worth a quick smoke test on a device/emulator after `flutter pub get`.

## Rendering performance

The home screen is a `CustomScrollView` rather than a single `ListView`:

- Fixed content (summary card, section label, loading/empty states) is one `SliverToBoxAdapter` — cheap, built once.
- The expense list is a `SliverList` backed by `SliverChildBuilderDelegate`, so cards are built lazily as they scroll into view instead of all at once, however long the list gets.
- Each card is wrapped in its own `RepaintBoundary`, so swiping or updating one card doesn't force its neighbours to repaint.

## Extending it

- **New feature**: `features/budget/` is the reference example — copy its `domain/data/presentation` shape for the next one.
- **New storage backend**: implement `ExpenseLocalDataSource` (or a new `ExpenseRemoteDataSource`) and swap the registration in `core/di/injection_container.dart` — nothing else changes.
- **New screen**: add a `GoRoute` in `core/router/app_router.dart`.
- **New platform integration**: define an interface in `core/` first (see `NotificationService`), implement it against the real plugin, and depend on the interface everywhere else — keeps the platform-specific bit swappable and out of anything that needs to be unit tested.
