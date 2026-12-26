# vip_app

A new Flutter project.

## Push notifications

The app uses the Firebase project `conferenceapp-ebca7`, and the Android
staging app uses `conference-staging-beb5d`. The client files are in the
repository and must match the app IDs:

| Platform | App ID | File |
|---|---|---|
| Android | `com.conference.app` | `android/app/google-services.json` |
| Android staging | `com.conference.app.staging` | `android/app/google-services-staging.json` |
| iOS | `ConferenceAPPLE` | `ios/Runner/GoogleService-Info.plist` |

`lib/api/push.dart` registers the phone with the API (`/api/device-tokens`)
after sign-in and removes it at sign-out.

The service account key (`*-firebase-adminsdk-*.json`) belongs on the server
only: the backend reads it from `Firebase__CredentialsPath`, with
`Firebase__Enabled=true`. Each server needs the key of the project its app uses. Never add it to this repository. iOS also needs an
APNs key uploaded in Firebase (Project settings → Cloud Messaging).
