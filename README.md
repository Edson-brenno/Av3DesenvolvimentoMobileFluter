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
