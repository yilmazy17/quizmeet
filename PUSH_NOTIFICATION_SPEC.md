# Push Notification Contract

The mobile app stores one FCM registration per installation at:

```text
users/{uid}/devices/{installationId}
```

Cloud Functions send message, match and report-resolution notifications.
Invalid FCM registrations are removed automatically.

## Admin announcements

Create a document in the named Firestore database `default`:

```text
announcements/{announcementId}
```

Broadcast to every signed-in app installation:

```json
{
  "title": "New feature",
  "body": "A short announcement body"
}
```

Send to one user by adding:

```json
{
  "title": "Account update",
  "body": "A short announcement body",
  "targetUserId": "firebase-auth-uid"
}
```

The `sendAnnouncement` Firestore trigger sends the notification when the
document is first created. Updating an existing document does not send it
again; create a new document for every delivery. Mobile clients cannot read
or write this collection.

## Report result

The `notifyReportResolution` trigger sends a result notification to
`reporterUserId` when an admin changes `status` to `closed` or `actioned`.
The existing report status contract remains:

```text
open -> reviewing -> closed | actioned
```
