# Onboarding Tutorial Firestore Spec

This document defines the admin-managed copy used by the quiz-building
tutorial shown during onboarding.

## Firestore location

- Database ID: `default`
- Collection: `constants`
- Document ID: `onboardingTutorials`
- Full path: `constants/onboardingTutorials`

Mobile clients may read this document but cannot write it. The existing
Firestore rule for `constants/{docId}` already enforces that restriction.
Writes must come from the Firebase Console, Admin SDK, or the admin panel.

## Document schema

```json
{
  "schemaVersion": 1,
  "enabled": true,
  "updatedAt": "Firestore server timestamp",
  "steps": {
    "categorySelection": {
      "enabled": true,
      "tr": {
        "title": "Kendi Quiz'ini Oluştur! 🎯",
        "body": "Seninle eşleşmek isteyenlerin yanıtlayacağı 5 ilgi alanını seçerek başla.\n\n..."
      },
      "en": {
        "title": "Create Your Own Quiz! 🎯",
        "body": "Start by choosing 5 interests that people who want to match with you will answer questions about.\n\n..."
      }
    },
    "categoryList": {
      "enabled": true,
      "tr": {
        "title": "Kategorilerini Hazırla",
        "body": "Seçtiğin kategorileri burada görebilirsin..."
      },
      "en": {
        "title": "Prepare Your Categories",
        "body": "You can see your selected categories here..."
      }
    },
    "addQuestion": {
      "enabled": true,
      "tr": {
        "title": "Sorunu Oluştur",
        "body": "Senin için örnek bir soru hazırladık..."
      },
      "en": {
        "title": "Create Your Question",
        "body": "We prepared a sample question for you..."
      }
    },
    "thresholdReview": {
      "enabled": true,
      "tr": {
        "title": "Eşleşme Eşiğini Belirle",
        "body": "Eşleşeceğin kişilerin testinden en az kaç doğru yapması gerektiğini..."
      },
      "en": {
        "title": "Set Your Match Threshold",
        "body": "Choose how many answers someone must get right..."
      }
    }
  }
}
```

## Field definitions

| Field | Type | Required | Description |
|---|---|---:|---|
| `schemaVersion` | integer | recommended | Start with `1`; reserved for future migrations. |
| `enabled` | boolean | optional | `false` disables all tutorial sheets. Defaults to `true`. |
| `updatedAt` | timestamp | recommended | Admin audit/display timestamp. The app does not depend on it. |
| `steps` | map | optional | Map keyed by the four immutable step IDs below. |
| `steps.<id>.enabled` | boolean | optional | `false` disables only that step. Defaults to `true`. |
| `steps.<id>.tr` | map | optional | Turkish localized content. |
| `steps.<id>.en` | map | optional | English localized content and fallback for unsupported locales. |
| `title` | string | optional | Bottom sheet heading. Blank/missing values use bundled fallback copy. |
| `body` | string | optional | Bottom sheet body. Blank/missing values use bundled fallback copy. Use `\n\n` for paragraphs. |

Immutable step IDs:

- `categorySelection`
- `categoryList`
- `addQuestion`
- `thresholdReview`

Do not rename these IDs in the admin panel. Display labels can be localized
independently.

## App resolution and fallback behavior

1. Tutorials are shown only in the onboarding quiz-builder flow, not while
   creating or editing a quiz later from My Quizzes.
2. Each step is shown once per signed-in user per running app session.
3. Locale `tr` reads the Turkish map. Every other locale reads English.
4. If the requested localized `title` or `body` is blank/missing, English is
   tried next and then the copy bundled in the app is used.
5. If the document is missing, malformed, offline, or unreadable, bundled
   Turkish/English copy is used automatically.
6. Setting global or step-level `enabled` to `false` intentionally returns no
   sheet and does not use fallback copy.
7. The app caches the first document read and listens for later changes, so
   admin edits become available without requiring a new app release.

## Admin panel validation

- Render four fixed step cards; do not allow arbitrary IDs.
- Provide `Enabled`, Turkish title/body, and English title/body fields.
- Require non-empty Turkish and English title/body before publishing, even
  though the app has fallbacks.
- Preserve line breaks and trim surrounding whitespace.
- Set `schemaVersion: 1` and `updatedAt: serverTimestamp()` on every save.
- Prefer saving the complete `steps` map in one update to avoid briefly
  publishing partially edited content.
- Show a preview using a scrollable modal bottom sheet because body copy may
  be long on small phones.

## Example Admin SDK write

```ts
await firestore.collection("constants").doc("onboardingTutorials").set(
  {
    schemaVersion: 1,
    enabled: true,
    steps,
    updatedAt: FieldValue.serverTimestamp(),
  },
  { merge: true },
);
```
