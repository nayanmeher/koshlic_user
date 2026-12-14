# Koshalic customer app: architecture guidelines

How the code in `lib/` is organised, and the rules every change must follow.
The import rules in section 3 are checked automatically by
`test/architecture/layer_rules_test.dart`, so a change that breaks them fails `flutter test`.

## 1. Overview

The app uses Clean Architecture with feature-first folders:

- **app**: the composition root. It starts the app, registers dependencies (GetIt) and builds the router (GoRouter). It is the only place that knows about every feature.
- **core**: shared building blocks with no feature knowledge: theme, widgets, errors, networking, configuration, route paths, utilities.
- **features**: one folder per product feature, each split into three layers:

```
presentation  (screens, widgets, cubits)
     │ depends on
     ▼
domain        (entities, repository interfaces, use cases)   ◄── data implements the interfaces
     ▲
     │ depends on
data          (data sources, models, repository implementations)
```

`domain` is plain Dart. `presentation` and `data` both depend on `domain` and never on each other. `app` connects them at start-up.

## 2. Folder structure

```
lib/
  main.dart                     entry point: error handlers, DI, runApp
  app/
    app.dart                    MaterialApp.router, theme, system UI
    app_bloc_observer.dart
    di/injection.dart           all GetIt registrations
    router/app_router.dart      GoRouter configuration (routes -> screens)
    router/app_shell.dart       bottom navigation shell
  core/
    config/                     AppConfig (values from --dart-define)
    constants/                  brand copy and other app-wide constants
    error/failures.dart         Failure types returned to presentation
    network/                    Dio factory and error mapping
    router/app_routes.dart      route paths, shared by app and features
    services/                   cross-feature services (none yet)
    theme/                      design tokens and AppTheme
    utils/                      AppLogger and small helpers
    widgets/                    reusable UI components
  features/<feature>/
    domain/
      entities/                 immutable business objects
      repositories/             repository interfaces
      usecases/                 optional, see section 6
    data/
      datasources/              local or remote sources
      models/                   JSON/DTO models (once an API exists)
      repositories/             repository implementations
    presentation/
      cubit/                    <name>_cubit.dart + <name>_state.dart
      pages/                    <name>_screen.dart, one per route
      widgets/                  widgets used only by this feature
```

Only create the folders a feature needs. A feature with no data yet, such as today's placeholder tabs, has just `presentation/pages/`. `features/onboarding/` is the reference implementation of all three layers.

Bundled files (fonts, images, icons, patterns) live in `assets/` at the project root. Their folders, naming and formats are in [assets.md](assets.md).

## 3. Dependency rules

| From | May import | Must not import |
|---|---|---|
| `core` | `core`, packages | `app`, `features` |
| `features/*/domain` | its own `domain`, another feature's `domain`, `core` (for `Failure`), `equatable` / `meta` / `collection` | `data`, `presentation`, Flutter, any other package |
| `features/*/data` | its own `data` and `domain`, `core`, packages | `presentation` |
| `features/*/presentation` | its own `presentation` and `domain`, `core`, packages | `data` (use the domain interface), `app` |
| any feature | another feature's **`domain` only** | another feature's `data` or `presentation`, `app` |
| `app`, `main.dart` | everything | (no restriction) |

Example: the splash screen needs to know whether onboarding is done, so `SplashCubit` depends on `OnboardingRepository` from `features/onboarding/domain`. It never touches onboarding's data classes.

## 4. Naming

- Files are `snake_case.dart`, named after their main class (`onboarding_cubit.dart` holds `OnboardingCubit`).
- Repository interface: `<Name>Repository` in `domain/repositories/`.
- Repository implementation: `<Name>RepositoryImpl` in `data/repositories/`.
- In-memory or mock implementation: `InMemory<Name>Repository`, used in tests and before a backend exists.
- Data source interface: `<Name>LocalDataSource` or `<Name>RemoteDataSource`. Implementations are prefixed with their technology, such as `SharedPreferencesOnboardingLocalDataSource` or (later) `Supabase<Name>RemoteDataSource`.
- Use case: a verb phrase such as `GetFeaturedProducts` or `PlaceOrder`, in `domain/usecases/get_featured_products.dart`.
- Presentation: `<Name>Cubit`, `<Name>State`, `<Name>Screen` for a routed page, and descriptive names for widgets (`OnboardingPageIndicator`).

## 5. Repository conventions

- **The interface lives in `domain`** and is an `abstract interface class` with `Future`-returning methods that use entities only. JSON, Dio and storage types never appear in a signature.
- **Implementations live in `data`**. They call one or more data sources and convert results to entities.
- **Errors:**
  - Data sources may throw any exception.
  - Repository implementations catch them and throw a `Failure` from `core/error/failures.dart`: `NetworkFailure`, `ServerFailure`, `StorageFailure` or `UnexpectedFailure`.
  - Use `NetworkErrorMapper.fromDioException` for Dio errors.
  - Nothing above the repository sees a raw exception.
- **Registration:**
  - Repositories and data sources are lazy singletons in `app/di/injection.dart`, registered against the interface type: `registerLazySingleton<OnboardingRepository>(...)`.
  - Swapping a mock for a real backend is a one-line change there.
- **No fake backends:** mock and in-memory implementations hold local sample data only. They never pretend to call a server.

## 6. Use-case conventions

Use cases are **optional**. A cubit may call a repository interface directly when it simply loads or saves data through one repository, as `OnboardingCubit` and `SplashCubit` do today.

Add a use case when an action:

- combines more than one repository (for example, placing an order from the bag, the address and the payment);
- contains a business rule that does not belong in a widget or cubit (price totals, stock checks, eligibility); or
- is needed by more than one cubit.

Shape:

```dart
/// lib/features/checkout/domain/usecases/place_order.dart
class PlaceOrder {
  PlaceOrder(this._orders, this._bag);

  final OrderRepository _orders;
  final BagRepository _bag;

  Future<Order> call(PlaceOrderParams params) async { ... }
}
```

- One public `call` method, so a use case is invoked like a function: `await placeOrder(params)`.
- Use cases live in `domain`, depend only on repository interfaces, and throw `Failure`s like repositories do.
- Register them as lazy singletons, since they hold no state, and inject them into cubits through the constructor.
- There is no shared `UseCase` base class: the `call` convention is enough, and a base class would add a type parameter to every use case.

This rule exists to avoid pass-through classes that only forward a single repository call.

## 7. Presentation conventions

- **One cubit per screen or flow**, holding all logic for it. Widgets only render state and forward user actions to the cubit; they contain no business logic.
- **State** is immutable and extends `Equatable`. Use a status enum (`OnboardingStatus`) when the screen keeps data across states, or a `sealed` class family (`SplashState`) when each state carries different data.
- **Cubits get dependencies through the constructor** and never call `getIt` themselves. They are registered as factories and provided per route in `app/router/app_router.dart` (`BlocProvider(create: (_) => getIt<OnboardingCubit>()..loadSlides())`).
- **Error states:** cubits catch `Failure` and expose its `message`; anything else maps to `UnexpectedFailure().message`. Screens show `AppErrorView` with a retry action.
- **Navigation side effects** (such as going home after onboarding) happen in a `BlocListener` with `context.go(AppRoutes.x)`, never inside the cubit.
- **UI building blocks** come from `core/widgets` and `core/theme` (`AppButton`, `AppSpacing`, `AppTypography`, and so on). Do not hard-code colours, sizes or text styles in features.

## 8. Navigation

- Route paths are constants in `core/router/app_routes.dart`, so features can navigate without depending on `app`.
- `app/router/app_router.dart` maps paths to screens and creates each screen's cubit.
- To add a route: add the path to `AppRoutes`, add a `GoRoute` in `AppRouter.create`, and add a routing test in `test/app/router/app_router_test.dart`.

## 9. Dependency injection

All registrations are in `configureDependencies()` (`app/di/injection.dart`), grouped in this order: core services, data sources, repositories, use cases, cubits, router.

| Kind | Lifetime |
|---|---|
| Config, Dio, storage clients | singleton / lazy singleton |
| Data sources, repositories, use cases | lazy singleton, registered by interface |
| Cubits | factory (each screen gets a fresh instance that its `BlocProvider` closes) |

Tests call `resetDependencies()` in `tearDown` and register fakes in place of the real implementations (see `test/helpers/test_app.dart`).

## 10. Testing

- Test files mirror `lib/` paths: `lib/core/router/app_routes.dart` is tested in `test/core/router/app_routes_test.dart`.
- Cubits: `bloc_test` with `mocktail` mocks of the repository interface.
- Repositories: test error mapping with a mocked data source.
- Screens and flows: widget tests through the real router, with `InMemory...` repositories registered in GetIt.
- `test/architecture/layer_rules_test.dart` enforces section 3.

## 11. Checklist: adding a feature

1. Create `lib/features/<feature>/` with only the layers it needs.
2. Domain: entities (`Equatable`), a repository interface, and use cases only if section 6 applies.
3. Data: data sources, a `<Name>RepositoryImpl` that maps errors to `Failure`s, and an `InMemory<Name>Repository` while there is no backend.
4. Presentation: cubit and state, screen, and feature widgets built from `core/widgets`.
5. Register everything in `app/di/injection.dart`, and add the route to `AppRoutes` and `AppRouter`.
6. Add tests for the cubit, repository and route, then run `dart format .`, `flutter analyze` and `flutter test`.
