# Content schema (Firestore)

The app has no built-in exams. Everything below is data, written by admins (admin dashboard, M11)
or the AI pipeline after human review (M10). Validation lives in `app/lib/src/features/content/domain/models.dart`
and `firebase/firestore.rules`.

`LocalizedText` = a string (English) or a map of language code → text, e.g. `{"en": "History", "hi": "इतिहास"}`.
The app shows the user's language, else English, else any.

## exams/{examId}
| field | type | notes |
|---|---|---|
| name | LocalizedText | required |
| description | LocalizedText | optional |
| order | int | sort order on dashboard |
| published | bool | only `true` is visible to students |

## exams/{examId}/subjects/{subjectId}
| field | type | notes |
|---|---|---|
| name | LocalizedText | |
| order | int | |
| topics | list of Topic | denormalised index so the exam screen costs 1 read per subject |

Topic: `{ id, name: LocalizedText, sets: [ { id, title: LocalizedText, questionCount, premium } ] }`

## questionSets/{setId}
One quiz = one document (≤ 200 questions; aim for 10–50).

| field | type | notes |
|---|---|---|
| examId, subjectId, topicId | string | |
| title | LocalizedText | |
| language | string | language of the questions, e.g. `en` |
| version | int | bump on every edit; attempts record it |
| published | bool | |
| premium | bool | readable only with an active `entitlements/{uid}` |
| questions | list of Question | |

Question: `{ id, text, options: [2–6 unique non-empty strings], correctIndex, explanation? }`

A set that fails validation is not shown as a quiz; the student sees "content error".

## users/{uid}/attempts/{attemptId}
Written by the app after a practice quiz; append-only.
`setId, setVersion, examId, subjectId, topicId, title, answers[int, -1 = skipped], correct, wrong, skipped, startedAt, finishedAt(server time)`.
Rules check `correct + wrong + skipped == answers.length`.

## entitlements/{uid}
`{ plan, expiresAt }`. Written only by Cloud Functions after Play purchase verification (M12).

## Not yet built
- Mock tests with server-side grading (`mockTests`, `mockKeys`), timed mode: need Cloud Functions (Blaze plan).
