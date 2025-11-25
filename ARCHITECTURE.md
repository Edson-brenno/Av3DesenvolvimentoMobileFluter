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
