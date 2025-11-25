
# LearnEnglish (Busuu-like) — Architecture & Developer Guide

This document describes the project's architecture, the main classes, their responsibilities, and how the parts interact. It also documents local auth behavior (Hive-based), migration strategy for `auth_box`, testing steps, and recommended next actions.

---

## Table of contents

- Overview
- Project layout (key folders & files)
- Core concepts and patterns
- Detailed class & component reference
	- Providers (presentation layer)
	- Models & TypeAdapters (data layer)
	- Repositories & Services
	- Usecases (domain layer)
	- Screens & Widgets (UI)
	- Tests
- Persistence: Hive boxes & keys
- Local Auth (implementation details)
- Migration strategy for `auth_box`
- How to run/test locally
- Security notes & production recommendations
- Next steps & suggestions

---

## Overview

This Flutter app is structured with a Clean-like separation:

- Presentation: UI screens and `ChangeNotifier` providers (uses `provider`).
- Domain: Usecases that express core operations (sign in/up/out, CRUD for lessons/vocab).
- Data: Repositories and services (Hive for local persistence, optional Firebase services for remote auth).

The app aims to be testable: providers are injectable/test-friendly and there are unit + widget tests in `test/`.

---

## Project layout (key files/folders)

- `lib/main.dart` — App entrypoint, Hive initialization, provider wiring.
- `lib/presentation/providers/` — `AuthProvider`, `LessonProvider`, `VocabProvider`.
- `lib/presentation/screens/` — `login_screen.dart`, `signup_screen.dart`, `lessons_screen.dart`, `lesson_player.dart`, etc.
- `lib/data/models/` — `lesson.dart`, `vocab.dart`, Hive TypeAdapters.
- `lib/data/repositories/` — repository implementations, e.g. `auth_repository_impl.dart`, `lesson_repository_impl.dart`.
- `lib/data/services/` — `firebase_auth_service.dart` (optional Firebase integration).
- `lib/domain/usecases/` — small usecase classes wrapping repository operations.
- `test/` — unit and widget tests. Helpers in `test/test_helpers.dart`.

---

## Core concepts and patterns

- Provider pattern: `ChangeNotifier` providers expose state to the UI and call usecases/repositories.
- Clean-ish layering: UI ↔ Providers ↔ Usecases ↔ Repositories ↔ Data sources.
- Local-only dev auth: a Hive-backed local multi-user auth is implemented for dev/test convenience (salt + SHA-256 hash per user).
- Hive for local persistence: TypeAdapters provided for `Lesson` and `Vocab`. Boxes used: `auth_box`, `vocab_box`, `lessons_box`.

---

## Detailed class & component reference

Below is a focused reference for the main classes and their responsibilities.

### Presentation / Providers

- `AuthProvider` (`lib/presentation/providers/auth_provider.dart`)
	- Responsibilities:
		- Expose authentication state to the UI: `isSignedIn`, `isLoading`, and `userEmail`.
		- Provide methods: `signIn(email, password)`, `signUp(email, password)`, `signOut()`.
		- Support two modes:
			- `useLocalAuth = true`: use `auth_box` (Hive) for local multi-user authentication. This avoids Firebase initialization in tests/development.
			- Default: use Firebase-backed repository/usecases.
		- Robustness:
			- Normalizes `auth_box` on initialization to prevent runtime cast errors.
			- Uses `try/finally` to ensure `_isLoading` is always reset.
		- Key internal helpers:
			- `_normalizeUsersInBox()` — migrates/normalizes `users` stored in `auth_box`.
			- `_readUsersFromBox()` — safe reader converting `Map<dynamic,dynamic>` -> `Map<String, Map<String,String>>`.

- `LessonProvider` (`lib/presentation/providers/lesson_provider.dart`)
	- Responsibilities: CRUD operations for lessons via a repository; expose `items` list and `loading` state.

- `VocabProvider` (`lib/presentation/providers/vocab_provider.dart`)
	- Responsibilities: CRUD operations for vocabulary entries via a repository.


### Models & TypeAdapters

- `Lesson` model (`lib/data/models/lesson.dart`)
	- Fields: `title`, `content`, `difficulty`, `completed`, `questions` (list of `Question`), etc.
	- TypeAdapter: custom read/write logic. The code includes safe reads to remain backwards-compatible with older formats (and recently removed `lastDurationSeconds`).

- `Vocab` model (`lib/data/models/vocab.dart`)
	- Fields relevant to vocabulary entries. Has a Hive TypeAdapter.

Notes on adapters:
- Keep adapter reads defensive: always try to detect missing fields or legacy shapes and provide defaults instead of throwing. This prevents RangeError/TypeErrors when reading older boxes.

### Repositories & Services

- `AuthRepositoryImpl` (`lib/data/repositories/auth_repository_impl.dart`)
	- Abstracts Firebase or other remote auth operations behind an interface used by usecases.

- `FirebaseAuthService` (`lib/data/services/firebase_auth_service.dart`)
	- Encapsulates `firebase_auth` API calls. The app's startup guards `Firebase.initializeApp()` so missing Firebase config does not crash during dev.

### Usecases (domain)

- `SignInUseCase`, `SignUpUseCase`, `SignOutUseCase` — each calls the repository and returns/propagates results.
- Provider constructs these usecases with either the Firebase-backed repository or a no-op repo for local mode to maintain testability.

### Screens & Widgets

- `LoginScreen` / `SignupScreen`
	- Use `AuthProvider` for operations. The screens show progress indicators while `auth.isLoading`.
	- Important UX: captures `ScaffoldMessenger.of(context)` or `Navigator.of(context)` before `await` calls, or ensures `mounted` checks, to avoid use_build_context_synchronously issues.

- `LessonsScreen`
	- Displays list of lessons (cards), FAB to add lesson, edit/delete actions.
	- Add/Edit dialogs are `StatefulBuilder`-based to support inline question editing.
	- Dialog question lists are rendered using `ConstrainedBox + SingleChildScrollView + Column` to avoid RenderViewport intrinsic sizing errors in widget tests.

- `LessonPlayer`
	- Runs Q&A flow, marks completion. (Note: timing/run behavior was removed per user request; no `lastDurationSeconds` is stored anymore.)

### Tests

- Unit tests:
	- `test/auth/local_auth_test.dart` — tests local auth signUp/signIn/signOut behaviors.
	- `test/auth/login_flow_unit_test.dart` — flow test without UI (sign up, sign out, sign in).

- Widget tests:
	- `test/presentation/widgets/add_lesson_dialog_test.dart` — asserts the Add Lesson dialog updates question count when adding a nested question.
	- `test/presentation/widgets/login_flow_test.dart` — widget test that simulates signup → sign in flow (may be fragile in some CI environments).

- `test/test_helpers.dart` contains helper utilities for mocking and pumping providers in widget tests.

---

## Persistence: Hive boxes & keys

- Boxes:
	- `auth_box` — holds local authentication data:
		- `users` → Map<String, Map<String, String>>
			- Each user: `{ 'salt': '<base64>', 'hash': '<sha256hex>' }`
		- `current_user` → `{ 'email': '<user email>' }`
	- `vocab_box` — stores `Vocab` objects.
	- `lessons_box` — stores `Lesson` objects.

- Important: legacy data may have `Map<dynamic, dynamic>` shapes or legacy fields. The provider includes normalization and safe readers to handle that.

---

## Local Auth (implementation details)

- On signUp (local mode):
	1. Generate a random salt (base64) via `_generateSalt()`.
	2. Compute SHA-256 over `salt + password` via `_hashPassword()`.
	3. Store under `users[email] = { 'salt': salt, 'hash': digest }`.
	4. Save `current_user` as `{ 'email': email }`.

- On signIn (local mode):
	1. Read `users` safely via `_readUsersFromBox()`.
	2. Find entry for email; if missing or hash mismatch, throw an exception (auth fails).
	3. On success, set `_localSignedIn`, `_localEmail`, and `current_user` in the box.

- Notes:
	- This approach is explicitly for development/demo; it uses one-round SHA-256 and is not secure for production. Use PBKDF2/Argon2 and secure storage for production.

---

## Migration strategy for `auth_box`

- Problem observed: older or malformed `users` objects were stored as `Map<dynamic,dynamic>` (or inner maps had dynamic keys/values), causing casts like `Map<String, Map<String,String>>.from(...)` to throw.
- Solution implemented:
	- `_normalizeUsersInBox()` is invoked at `AuthProvider` initialization (when `useLocalAuth=true`). It:
		- Reads raw `users` value from the box.
		- Converts keys and inner keys/values to strings and retains only entries that contain both `salt` and `hash`.
		- If nothing valid remains, it deletes the `users` key to avoid confusion.
		- Ensures `current_user` points to a known user; otherwise deletes `current_user`.
	- `_readUsersFromBox()` is a safe reader used by `signIn` / `signUp` to convert any shape to the canonical `Map<String, Map<String,String>>` before use.

- Further options (if needed):
	- Add a version key to the box (e.g., `auth_box_version`) to implement more complex migrations later.
	- Provide a dev-only `clearAuthBoxOnStart` flag if you routinely want to wipe dev data.

---

## How to run & test locally

- Initialize and run the app (dev):
	```powershell
	flutter pub get
	flutter run
	```

- Run a single test file (unit test):
	```powershell
	flutter test test/auth/local_auth_test.dart -r expanded
	```

- Run a widget test (may be sensitive to environment/timeouts):
	```powershell
	flutter test test/presentation/widgets/add_lesson_dialog_test.dart -r expanded
	```

- Run full test suite (recommended in CI):
	```powershell
	flutter test -r expanded
	```

- If tests hang in your environment, try the targeted unit tests first (these avoid widget harness complexity).

---

## Security notes & production recommendations

- Do not use the Hive local auth approach for production; replace with Firebase Auth, or if storing credentials, use a secure KDF (PBKDF2, Argon2) and a secure storage mechanism.
- When enabling remote auth, ensure `Firebase.initializeApp()` is properly configured on each platform (Android: `google-services.json`, iOS: appropriate plist entries) before enabling `useLocalAuth=false`.
- Avoid storing raw passwords or weak hashes.

---

## Next steps & suggestions

- Add CI checks (GitHub Actions) to run `flutter analyze` and `flutter test` on each push.
- Consider adding a small migration summary test that constructs an `auth_box` in the legacy shape and asserts `_normalizeUsersInBox()` converts it correctly.
- For production: replace local auth with Firebase Auth usecases + repository, keep `AuthProvider` injectable so tests remain simple.

---

## Contacts & references

- Tests live in `test/`.
- If you need an exported patch or a focused PR for a subset of these changes, tell me which files and I will prepare it.


*Generated on "2025-11-25T00:00:00.000Z" by development tooling.*

