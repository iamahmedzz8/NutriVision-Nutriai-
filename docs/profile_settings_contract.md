# Profile and settings contract

This feature reads the signed-in user's profile from `users/{uid}`. The UID comes
from Firebase Auth. Editing updates only `name`, `dietaryPreferences`, and
`updatedAt`; it requires the account document to exist and does not replace
`uid`, `email`, or `createdAt`. Account creation and email/password changes belong
to the Auth feature.

Account settings live at `users/{uid}/settings/preferences`. The fields are
`language` (`en` or `ar`), `themeMode` (`system`, `light`, or `dark`),
`notificationsEnabled`, `mealRemindersEnabled`, `hydrationRemindersEnabled`,
and `updatedAt`. A missing settings document supplies display defaults without
writing a document. Changes merge into the document and use a server timestamp.
Language and theme are also stored locally so they still work offline. A stored
account value takes priority when the Firebase session loads. Units remain a
device preference because the shared Firestore schema has no units field.

The notification screen has no live notification feed yet, and toggles do not
schedule local reminders or FCM messages. The current Auth screens are UI demos;
until the Auth feature signs in through Firebase, profile editing and account
settings remain in guest state. Logout acts on a real Firebase session when one
exists. Real account switching and Firestore permission behavior need integration
tests once Auth is connected.
