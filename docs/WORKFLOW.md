# Development workflow (Android phone only)

Choice: **GitHub repository + GitHub Codespaces (in Chrome) + GitHub Actions (builds the APK).**

Why this over Firebase Studio:
- Code lives in a git repo you own, downloadable as a zip any time.
- Actions builds the APK in the cloud, so you install test builds straight on your phone.
- Codespaces is a full VS Code + terminal in the browser with Flutter preinstalled by `.devcontainer/`.
- Free tier: 120 core-hours/month (= 60 h on the default 2-core machine) and 15 GB storage; Actions is free on public repos and 2,000 min/month on private ones.

Firebase Studio stays a fallback if Codespaces hours run out.

## One-time setup (you do these, I cannot)

1. In Chrome on the phone, create a GitHub account at github.com (your own password and 2FA).
2. Create a new **private** repository, e.g. `exam-app`, with no README.
3. On the repo page: Code -> Codespaces -> "Create codespace on main". Tip: Chrome menu -> "Desktop site" gives the full editor.
4. Upload the project: in the Codespace file explorer, drag/upload `exam-app.zip`, then in the terminal:
   ```
   unzip exam-app.zip -d /tmp/x && cp -r /tmp/x/exam-app/. . && rm -rf /tmp/x exam-app.zip
   git add . && git commit -m "Milestone 3: Flutter foundation" && git push
   ```
5. The container installs Flutter on first open (a few minutes).

## Daily loop

```
cd app
flutter pub get
flutter analyze
flutter test
```

Push -> Actions tab -> latest "CI" run -> Artifacts -> `app-debug-apk` -> download -> install on phone
(allow "install unknown apps" for Chrome once).

Stop the Codespace when done (Codespaces menu -> Stop) to save hours; it also auto-stops after 30 min idle.

## Firebase config (from milestone 5)

Firebase client config (apiKey, appId, projectId, ...) is not a secret: it ships inside every APK, and data is
protected by Firestore rules. Decision (2026-12-14, owner approved):
- **Dev** config is committed as `app/env/firebase.dev.json`. CI uses it for debug APKs.
  Run locally with `flutter run --dart-define-from-file=env/firebase.dev.json`.
- **Prod** config is never committed: it goes in the `FIREBASE_ENV_JSON` GitHub secret (milestone 15).
- `app/env/firebase.json` stays gitignored for local overrides.

## Rules tests

```
cd firebase/rules-test
npm install
npm run test:emu      # needs Java 21+ and firebase-tools
```
