# Release package (Play Store)

Owner-only steps are marked **[owner]**. Account steps: `docs/OWNER_STEPS.md`.

## What is ready
| Item | Where |
|---|---|
| Release signing (upload key from `android/key.properties` or env vars; DEV key fallback for test APKs) | `app/android/app/build.gradle.kts` |
| Upload-key maker (you type the password; nothing stored in git) | `app/tool/make_upload_key.ps1` |
| Signed bundle build (manual CI workflow) | `.github/workflows/release.yml` → artifact `ChakiriSathi-release-aab` |
| Privacy policy / terms (hosted) | https://exam-app-dev-7c0de.web.app/privacy.html · /terms.html (source `admin/web/`) |
| In-app account deletion + processing | Settings → Delete my account; `node src/local.js deletions` in the daily run |
| Store listing EN + OR | `docs/store/listing-en.md`, `listing-or.md` |
| Data safety answers, content rating, target audience | `docs/store/data-safety.md` |
| Screenshots (1080×2340, real app screens) | `docs/store/screenshots/` (regenerate: `flutter test tool/store_screenshots_test.dart --update-goldens`) |
| App icon 512×512 (same design as launcher icon) | `docs/store/icon-512.png` |
| Feature graphic 1024×500 | `docs/store/feature-1024x500.png` |

## 1. Upload key **[owner, once]**
1. PowerShell in the repo: `powershell -ExecutionPolicy Bypass -File app\tool\make_upload_key.ps1`
2. Type a strong password twice (keytool asks). Save it in a password manager. Back up `%USERPROFILE%\chakirisathi-upload.jks` (e.g. pen drive). Losing both = Google support reset.
3. GitHub repo → Settings → Secrets and variables → Actions → New secret:
   - `UPLOAD_KEYSTORE_BASE64`: run `[Convert]::ToBase64String([IO.File]::ReadAllBytes("$env:USERPROFILE\chakirisathi-upload.jks")) | Set-Clipboard` and paste.
   - `UPLOAD_STORE_PASSWORD` and `UPLOAD_KEY_PASSWORD`: the password (same for both).
   - `FIREBASE_ENV_JSON` is optional: without it the build uses `env/firebase.dev.json`, the database that holds all content (first launch uses this one).
   - AdMob IDs are built in to the release workflow (app `ca-app-pub-2017644860240554~1379644089`, banner `practice-banner` `ca-app-pub-2017644860240554/8192464440`); debug/CI test APKs keep Google's test ads. Secrets `ADMOB_APP_ID`/`ADMOB_BANNER_ID` override.
4. Actions → "Release bundle" → Run workflow → download `ChakiriSathi-release-aab`. Use **Play App Signing** (default) when uploading.

## 2. Production Firebase plan
- New project `chakirisathi-prod` **[owner creates it in console.firebase.google.com; Claude does the rest]**, Firestore in `asia-south1`, Google sign-in on.
- Add Android app with the final application ID; add SHA-1/SHA-256 of the upload key and of Play's app-signing key (Play Console → Setup → App signing).
- Deploy rules: add `prod` alias to `.firebaserc`, `firebase deploy --only firestore,hosting --project prod`. Privacy/terms move to `https://chakirisathi-prod.web.app` (set GitHub variable `LEGAL_BASE_URL`).
- Content: run the pipeline import against prod (`FIREBASE_PROJECT=chakirisathi-prod node src/local.js import content/imported/**/*.json`), then the daily task for prod.
- Admin claim for the owner on prod (same script as dev).
- Restrict API keys (Google Cloud → Credentials), enable App Check (Play Integrity) — free.
- **Blaze plan** (pay-as-you-go, free tier included; set a budget alert of Rs 500): needed for Cloud Functions → server purchase check, parent email verification (release blocker for under-18), phone OTP, server-graded mocks. Until then the Spark-compatible app works as is.

## 3. Play Console checklist **[owner]**
1. App content: privacy policy URL, ads = yes, data safety (`docs/store/data-safety.md`), target audience 18+, content rating questionnaire, government-app declaration = not a government app, account deletion URL.
2. Store listing: paste EN text, add Odia translation, icon, feature graphic, 4+ screenshots.
3. Testing → Internal testing → create release → upload `.aab` → add your Gmail as tester → install from the opt-in link.
4. Closed testing with 12+ testers for 14 days (required for new personal accounts), then Production.

## 4. Manual phone checks before production
Sign in with Google · Odia/English switch · age (under 18 is stopped) · goals · notes → topic test · mock submit · Previous papers links open · Updates shows dates · notification arrives after a calendar import · Ask a doubt → answered next day · Premium purchase with a license-test account · test banner on Practice (none for Premium) · Settings → Delete my account → data gone after `node src/local.js deletions`.
