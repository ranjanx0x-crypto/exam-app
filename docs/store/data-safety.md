# Play Console → App content → Data safety (answers)

**Does your app collect or share user data?** Yes. **Encrypted in transit?** Yes. **Can users request deletion?** Yes (in app: Settings → Delete my account; web: privacy policy).

| Data type | Collected | Shared | Optional? | Purpose |
|---|---|---|---|---|
| Personal info → Name | Yes | No | Required | Account management, App functionality |
| Personal info → Email address | Yes | No | Required | Account management |
| Personal info → User IDs | Yes | No | Required | Account management, App functionality |
| Personal info → Other info (date of birth; parent/guardian name, relationship, email for under-18) | Yes | No | Required | Account management, legal compliance (parental consent) |
| App activity → App interactions (progress, scores, weak topics) | Yes | No | Required | App functionality, Personalisation |
| App activity → Other user-generated content (doubt questions) | Yes | No | Optional | App functionality |
| Financial info → Purchase history (subscription status from Play) | Yes | No | Optional | App functionality |
| Device or other IDs (FCM token; advertising ID via AdMob for free users) | Yes | Yes (AdMob) | Required for ads | Advertising, App functionality (notifications) |
| App info and performance → Crash logs, Diagnostics (Google SDKs) | Yes | No | Required | Analytics |
| Location → Approximate (IP, by AdMob) | Yes | Yes (AdMob) | Required for ads | Advertising |

Not collected: precise location, contacts, photos/videos, audio, files, messages, health, calendar, web browsing.

**Ads**: Contains ads = Yes (AdMob). **Target audience**: 13–15, 16–17, 18+ (not "children under 13"). Families policy: ads for under-18 are non-personalised and PG-rated.
**Content rating questionnaire**: Education; no violence, no user-to-user chat (doubts are private to the student), no gambling → expected rating: Everyone / PEGI 3 / IARC 3+.
**Account deletion URL** (required field): https://exam-app-dev-7c0de.web.app/privacy.html (section "Your rights") — change to the production domain.
