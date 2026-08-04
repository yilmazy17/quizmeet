# Push Notification Contract

The mobile app stores one FCM registration per installation at:

```text
users/{uid}/devices/{installationId}
```

Cloud Functions send message, match and report-resolution notifications.
Invalid FCM registrations are removed automatically.

Each device document contains `languageCode: "tr" | "en"`. The app keeps
this value synchronized with its effective language (explicit Profile
selection, or device language while "System" is selected). Each installation
is subscribed to exactly one announcement topic:

```text
all_users_tr
all_users_en
```

The old `all_users` topic is unsubscribed automatically after an app update.

## Admin announcements

Create a document in the named Firestore database `default`:

```text
announcements/{announcementId}
```

Recommended: publish both translations in one document. Each language is sent
only to its matching topic:

```json
{
  "translations": {
    "tr": {
      "title": "Yeni özellik",
      "body": "Kısa Türkçe duyuru metni"
    },
    "en": {
      "title": "New feature",
      "body": "A short English announcement body"
    }
  }
}
```

To target only one language, provide `language` with a single title/body:

```json
{
  "language": "tr",
  "title": "Yeni özellik",
  "body": "Bu duyuruyu yalnızca Türkçe kullanıcılar alır"
}
```

Send to one user by adding `targetUserId`. With translations, each of that
user's devices receives its own language:

```json
{
  "targetUserId": "firebase-auth-uid",
  "translations": {
    "tr": {"title": "Hesap güncellemesi", "body": "Türkçe metin"},
    "en": {"title": "Account update", "body": "English copy"}
  }
}
```

Legacy documents containing only `title` and `body`, without `language`, are
still accepted and sent to both language topics with the same copy. Admin UI
should use `translations` for all new broadcasts.

The `sendAnnouncement` Firestore trigger sends the notification when the
document is first created. Updating an existing document does not send it
again; create a new document for every delivery. Mobile clients cannot read
or write this collection.

## Report result

The `notifyReportResolution` trigger sends a result notification to
`reporterUserId` when an admin changes `status` to `closed` or `actioned`.
Match and report-result system copy is resolved from each device's
`languageCode`; message notification copy is the sender name and message text.
The existing report status contract remains:

```text
open -> reviewing -> closed | actioned
```
