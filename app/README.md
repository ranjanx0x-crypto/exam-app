# app (student client)

Flutter 3.50.3 / Dart 3.14.3. Material comes from `package:material_ui` (Flutter 3.47+ split).

```
flutter pub get          # also generates lib/src/l10n/app_localizations*.dart
flutter analyze
flutter test
flutter run --dart-define-from-file=env/firebase.json
```

`env/firebase.json` is optional and gitignored; copy `env/firebase.example.json` and fill it from your Firebase console.
Without it the app runs and shows "server not configured".

Add a language: create `lib/src/l10n/app_<code>.arb`, run `flutter gen-l10n`. The language picker appears automatically.
