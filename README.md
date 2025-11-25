# av3_dev_mobile

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## LearnEnglish (Busuu-like) - Project Overview

This workspace contains a small learning app scaffold built with Clean Architecture principles:

- **Authentication**: Firebase Authentication (email/password)
- **Persistence**: Local persistence with Hive (vocabulary storage)
- **Architecture**: Separation into `data`, `domain`, `presentation` layers with repositories and services
- **UI**: Login, Signup, Home with BottomNavigationBar, Lessons list and Vocab CRUD

Setup notes:

1. Add your Firebase app configuration for Android/iOS/web. Follow the official Firebase Flutter setup: https://firebase.flutter.dev/docs/overview
2. Place `google-services.json` (Android) and `GoogleService-Info.plist` (iOS) in the appropriate platform folders.
3. Run `flutter pub get` and then `flutter run`.

This project is intended for learning and can be extended with remote APIs, more domain use-cases, tests and CI.

## Project structure and notes

- `lib/data/` — implementations that interact with external systems (Firebase, Hive). Keep SDK-specific code here.
- `lib/domain/` — pure Dart business logic: entities, repository interfaces, usecases.
- `lib/presentation/` — UI: widgets, screens, providers (ChangeNotifier).

## Firebase setup (required for Authentication)

1. Create a Firebase project at https://console.firebase.google.com
2. Add an Android app and/or iOS app. For Android, register the package name that matches `android/app/src/main/AndroidManifest.xml` (usually `com.example.app`). For iOS, register the bundle id in Xcode.
3. Download the configuration files and place them in the project:
	 - Android: `google-services.json` -> place in `android/app/`
	 - iOS: `GoogleService-Info.plist` -> place in `ios/Runner/`
4. Follow the platform-specific steps in the FlutterFire docs: https://firebase.flutter.dev/docs/installation
5. Enable Email/Password sign-in in the Firebase Console (Authentication -> Sign-in method).

Notes: without correct Firebase config files the app will compile but authentication will fail at runtime.

## Hive (local persistence)

- The app uses `hive` and `hive_flutter` for lightweight local persistence.
- Boxes used in this project:
	- `vocab_box` — stores `Vocab` items (word, meaning, example)
	- `lessons_box` — stores `Lesson` items (title, content, difficulty, completed)
- Boxes and adapters are registered and opened in `lib/main.dart` during app initialization.

## Run the app

1. Install dependencies and generate required files (if any):
```powershell
cd 'C:\Users\brenn\Documents\av3_dev_mobile'
flutter pub get
```
2. Start the application on a connected device or emulator:
```powershell
flutter run
```

## Testing

- I recommend adding unit tests for usecases and providers. A starting command:
```powershell
flutter test
```

## Contributing / Commits

- The project follows small, focused commits per feature (example commit messages are present in the local git history).
- If you push to a remote, create a feature branch per major change, open PRs, and include screenshots for UI changes.

