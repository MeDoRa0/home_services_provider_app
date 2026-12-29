# Bytk Tamam - Provider

Provider app (Flutter, Android and iOS) of the Bytk Tamam home-services project.

The customer app, admin panel, Supabase backend and shared Dart code live in `home_services_app`. This app reads the shared code from `../home_services_app/packages/shared`, so keep the two folders side by side:

```text
programming/
  home_services_app/
  home_services_provider_app/
```

## Run

Requires Flutter 3.50.4, and macOS with Xcode for iOS builds. Copy `env.example.json` to `env.json` and fill in the values. `env.json` is ignored by Git.

```bash
flutter pub get
flutter run --dart-define-from-file=env.json
```

## Checks

CI runs the same commands, plus an iOS build without code signing.

```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
flutter build apk --debug --dart-define-from-file=env.example.json
```
