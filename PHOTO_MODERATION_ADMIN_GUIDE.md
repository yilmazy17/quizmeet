# Photo Moderation — Admin Panel Integration Guide

## Purpose

User photos are stored in the `photos` array on `users/{uid}`. A user needs
between 1 and 5 photos to complete onboarding, but the profile is excluded
from Discover until at least one photo has `isVerified: true`.

Only verified photos are exposed by the mobile app in Discover and matched
user profiles. Pending and rejected photos remain visible to their owner in
Profile so they can understand their moderation state.

## Firestore schema

```json
{
  "photos": [
    {
      "id": "photo_1722944123456789_0",
      "url": "https://firebasestorage.googleapis.com/...",
      "isVerified": false,
      "status": "pending",
      "order": 0
    }
  ]
}
```

Photo fields:

- `id`: Stable unique identifier. It also identifies the Storage object at
  `users/{uid}/photos/{id}.jpg` for newly uploaded photos.
- `url`: Firebase Storage download URL.
- `isVerified`: The source of truth for mobile visibility. Only `true` is
  visible to other users.
- `status`: Moderation status: `pending`, `approved`, or `rejected`. The field
  is retained for admin workflow, but mobile visibility still depends on
  `isVerified`.
- `order`: Display order from `0` to `4`. The lowest approved order becomes
  the visible main photo.

Keep `id` values and `order` values unique inside one user's array. The array
must contain no more than five items.

## Approval workflow

For an approved photo, update both fields together:

```json
{
  "isVerified": true,
  "status": "approved"
}
```

For a photo that still needs review:

```json
{
  "isVerified": false,
  "status": "pending"
}
```

For rejection, either:

1. Remove the photo map from the `photos` array. This is the recommended flow
   for inappropriate content. The `cleanupRemovedUserPhotos` trigger deletes
   the corresponding Storage object automatically.
2. Keep it for audit/UI purposes with `isVerified: false` and
   `status: "rejected"`. It will not be shown to other users.

Never mark `status: "approved"` without also setting `isVerified: true`.
The app intentionally treats `isVerified` as the security-sensitive source of
truth.

## Discover behavior

- Zero approved photos: user is not returned in Discover.
- One or more approved photos: user can appear in Discover when all existing
  quiz, gender, age, location, cooldown, and block filters also pass.
- Only approved photos are sent to the Discover/profile presentation model.
- If an admin removes the last approved photo, the user stops appearing in
  subsequent Discover fetches.
- The same approved-only filter is used in matched Chat profiles.

## Mobile/backend write security

- On onboarding, Firestore rules accept 1–5 photo maps only when each one has
  `isVerified: false` and `status: "pending"` (or no status).
- After initial creation, Firestore rules reject every direct mobile-client
  change to `users/{uid}.photos`.
- Profile photo edits call the authenticated `updateUserPhotos` Cloud
  Function. The function preserves moderation fields for unchanged photo IDs
  and forces new/replaced photos to `isVerified: false`, `status: "pending"`.
- The callable validates that new URLs point to the signed-in user's own
  `users/{uid}/photos/{id}.jpg` Storage path.
- Firebase Admin SDK and Firestore Console operations bypass client rules.
  The admin panel must perform moderation writes from a trusted backend using
  Admin SDK credentials, never directly from browser/mobile Firestore client
  credentials.

Deploy these backend resources before releasing the matching mobile build:

```bash
firebase deploy --only functions:updateUserPhotos,functions:cleanupRemovedUserPhotos,firestore:rules,storage
```

## Admin panel implementation notes

1. Read user documents and flatten their `photos` arrays into moderation
   rows keyed by `{uid}:{photo.id}`.
2. Show `status == "pending"` and/or `isVerified == false` items in the review
   queue. Because photos are embedded array maps, Firestore cannot efficiently
   query an arbitrary nested photo status; for the first admin version, page
   through users and filter the arrays in the trusted backend.
3. On approval/rejection, use a Firestore transaction:
   - re-read `users/{uid}`;
   - locate the photo by `id` (never by array index);
   - modify or remove that item;
   - preserve all other photo maps and their current fields;
   - write the complete updated array.
4. Do not overwrite the whole array from stale UI state. A user may upload,
   replace, or remove a photo while an admin review screen is open.
5. Sort by `order` for display, but use `id` for mutation identity.

For a larger moderation volume, add a server-maintained moderation queue
collection (for example `photoModerationQueue/{uid}_{photoId}`) instead of
scanning user documents. The embedded `users/{uid}.photos` array remains the
canonical mobile profile state.

## Legacy data migration

Older documents may contain string URLs:

```json
{ "photos": ["https://.../0.jpg", "https://.../1.jpg"] }
```

The mobile app reads these defensively as pending/unverified, so legacy users
will not appear in Discover until migrated and approved. Migrate each string
to an object before moderation:

```json
{
  "id": "legacy_0",
  "url": "https://.../0.jpg",
  "isVerified": false,
  "status": "pending",
  "order": 0
}
```

After manual review, set approved legacy records to `isVerified: true` and
`status: "approved"`. Legacy Storage filenames remain `0.jpg`–`4.jpg`; the
cleanup trigger intentionally does not delete `legacy_*` paths because their
record ID does not match the historical filename.
