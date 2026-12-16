# Owner steps (account, payment, terms: only you can do these)

Everything else is built and tested. Do these when you are ready; tell Claude when one is done.

## A. Play Console (one-time USD 25) — needed for release, subscriptions and ads
⏳ Blocked: Play sign-up first asks you to turn on **2-step verification** on the Google account (myaccount.google.com → Security).
1. https://play.google.com/console → sign up (personal or organisation account; organisation needs a D-U-N-S number). Pay USD 25. Verify identity (takes 1–3 days).
2. Decide the **application ID** for ever (suggestion: `in.prepodisha.app`). Tell Claude; it updates the app, Firebase and the signing setup.
3. Create app → name "PrepOdisha", default language English (India), App, Free.
4. Tell Claude when done: it gives you the upload bundle (`.aab`) and the listing text (`docs/store/`).

## B. Subscriptions (after A, and a payments profile in Play Console)
1. Play Console → your app → **Monetize with Play → Products → Subscriptions → Create subscription**.
2. Product ID: `prepodisha_premium` (exactly this). Name: PrepOdisha Premium.
3. Add base plan `monthly`: auto-renewing, 1 month, price INR 49. Activate.
4. Add base plan `yearly`: auto-renewing, 1 year, price INR 399. Activate.
5. **Setup → License testing**: add your Gmail so test purchases are free.
6. Until the product exists, the app keeps every feature free ("Premium is not on sale yet").
7. Later (Blaze plan): server check of purchases (Cloud Function) for premium question sets.

## C. AdMob (free)
✅ 1–4 done 2026-12-16 (app PrepOdisha `ca-app-pub-2017644860240554~1379644089`, banner `ca-app-pub-2017644860240554/8192464440`, wired into the release workflow). Also done: GDPR + US-states messages published, ad content rating PG. Owner left: AdMob → Payments → complete payment profile ("Fix it" banner); after Play listing: Apps → Add store.
1. https://admob.google.com → sign in with the same Google account → accept terms.
2. Apps → Add app → Android → "Is the app listed on a store?" No (for now) → name PrepOdisha.
3. Copy the **App ID** (`ca-app-pub-…~…`).
4. Ad units → Add → **Banner** → name "practice-banner" → copy the **ad unit ID** (`ca-app-pub-…/…`).
5. Privacy & messaging → **GDPR** and **US states** messages: create and publish (the app already shows them via UMP when required).
6. App settings → **Content rating: PG** (you have under-18 users) and turn on "Tag for under age of consent" handling as default if offered.
7. Give Claude the two IDs in chat (they are not secret). Until then the app shows Google's TEST ads only.

## D. Upload key, production Firebase, Blaze (when you want to launch)
See `docs/RELEASE.md` sections 1–3 (upload key: one PowerShell command; you type the password).

## E. Restrict Firebase API keys (free, 5 minutes)
Google Cloud console → project exam-app-dev-7c0de → APIs & Services → Credentials → each "API key":
Android key → Application restrictions: Android apps → package `com.examprep.exam_app` + SHA-1 of the signing key.
Browser key → Websites → `exam-app-dev-7c0de.web.app/*`.
