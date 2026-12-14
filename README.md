# exam-app

Commercial exam-preparation platform: Flutter Android app, Firebase backend, AI question pipeline, admin dashboard.

| Folder | What |
|---|---|
| `app/` | Flutter student app (milestone 3 foundation) |
| `admin/` | Flutter Web admin dashboard (milestone 11) |
| `packages/core/` | Shared Dart models (milestone 7) |
| `functions/` | Cloud Functions, TypeScript (milestone 5+) |
| `firebase/` | Firestore rules and indexes |
| `docs/` | Architecture, risks, workflow, features, changelog |
| `.devcontainer/` | GitHub Codespaces setup |
| `.github/workflows/` | CI: analyze, test, build APK |

Start here: `docs/WORKFLOW.md` (phone setup), then `docs/FEATURES.md` (status).

## Run the app

```
cd app
flutter pub get
flutter test
flutter run --dart-define-from-file=env/firebase.json   # file optional; copy from env/firebase.example.json
```
