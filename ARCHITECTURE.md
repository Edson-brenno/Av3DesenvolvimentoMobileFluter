# Architecture Overview

This project follows a simplified Clean Architecture split across three layers:

- `domain/` — Entities and repository interfaces. Pure Dart, no external packages.
- `data/` — Implementations of repositories and services (e.g., Firebase wrapper, Hive models).
- `presentation/` — UI: screens, providers (ChangeNotifier), and widgets.

Key responsibilities:
- Services (e.g., `FirebaseAuthService`) call external SDKs and provide a thin, testable wrapper.
- Repositories (`AuthRepository`) define the contract used by the app; `AuthRepositoryImpl` lives in `data/` and uses services.
- Providers (in `presentation/providers`) orchestrate use-cases and notify the UI.

This scaffold is intentionally small so you can extend it with UseCase classes, more robust error handling, and unit tests.

Guidelines & responsibilities

- Keep SDK-specific code out of `domain/` — domain classes must be pure Dart and easy to test.
- Keep side-effects in `data/` (network, DB, file system).
- Providers in `presentation/` should only coordinate usecases and transform results for widgets.

Example flow (Sign-in):

1. `LoginScreen` calls `AuthProvider.signIn(email, password)`.
2. `AuthProvider` calls `SignInUseCase`.
3. `SignInUseCase` uses `AuthRepository` interface.
4. `AuthRepositoryImpl` (in `data/`) uses `FirebaseAuthService` to call Firebase SDK.
5. Result flows back to provider and UI updates.

Testing tips

- Unit-test usecases by mocking the repository interface.
- Unit-test providers by injecting fake repositories or by initializing providers with test boxes (Hive supports in-memory boxes).

