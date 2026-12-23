# CI: APK and IPA builds

`.github/workflows/build.yml` runs on every push, and by hand from the
Actions tab ("Run workflow", where the API address can be changed).

| Job | Runner | Output (Actions → run → Artifacts) |
|---|---|---|
| Android APK | `ubuntu-latest` | `android-apk`, `android-debug-symbols` |
| iOS IPA | `macos-latest` | `ios-ipa`, `ios-debug-symbols` |

Files are named `international-conference-<run number>-<commit>.apk|ipa`.
The run number is also the build number. Artifacts are kept for 14 days,
the debug symbols for 30 (needed to read crash stack traces, since builds
are obfuscated).

The app talks to the test API (`http://41.128.145.3:8081`) unless another
address is given when running the workflow by hand.

## Without secrets

The workflow works with no secrets at all:

- The APK is signed with a throwaway debug key. It installs on any Android
  phone, but cannot go on Google Play, and each run's key is different, so a
  new build must be installed after uninstalling the old one.
- The IPA is **unsigned**. It cannot be installed on an iPhone until it is
  signed with an Apple certificate.

## Secrets (Settings → Secrets and variables → Actions)

### Android (store-ready, same key every build)

| Secret | Value |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | `base64 -i release.jks` |
| `ANDROID_KEYSTORE_PASSWORD` | keystore password |
| `ANDROID_KEY_ALIAS` | key alias |
| `ANDROID_KEY_PASSWORD` | key password |

Create the keystore once and keep it and its passwords safe: losing it means
the app can never be updated on Google Play.

```bash
keytool -genkeypair -v -keystore release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Locally, the same values go in `android/key.properties` (git-ignored):

```
storeFile=/absolute/path/release.jks
storePassword=...
keyAlias=upload
keyPassword=...
```

### iOS (installable IPA)

Needs an Apple Developer account and an App ID `ConferenceAPPLE`.

| Secret | Value |
|---|---|
| `IOS_CERTIFICATE_P12_BASE64` | Apple Distribution certificate exported as .p12, then `base64 -i cert.p12` |
| `IOS_CERTIFICATE_PASSWORD` | the .p12 export password |
| `IOS_PROVISIONING_PROFILE_BASE64` | `base64 -i profile.mobileprovision` |
| `IOS_TEAM_ID` | 10-character Team ID |
| `IOS_EXPORT_METHOD` | optional: `ad-hoc` (default, for registered test iPhones), `app-store` or `enterprise` |

The profile type must match the export method: an Ad Hoc profile lists the
iPhones it can be installed on; an App Store profile is for TestFlight and the
App Store.

The App ID needs the **Push Notifications** capability, and the profile must
be created after turning it on. Otherwise signing fails on `aps-environment`.

### Email after each build

The `notify` job emails the download links from a Gmail account after every
run where at least one build succeeded (the email says which ones).

| Where | Name | Value |
|---|---|---|
| Secret | `GMAIL_USERNAME` | the Gmail address that sends the email |
| Secret | `GMAIL_APP_PASSWORD` | a Gmail **App Password** for that account (not its normal password) |
| Variable | `BUILD_NOTIFY_TO` | recipient address(es), comma-separated |

To get an App Password: turn on 2-Step Verification for the Gmail account,
then create one at https://myaccount.google.com/apppasswords. On a Google
Workspace account, the admin must allow App Passwords.

The files are linked, not attached: the APK is ~56 MB and Gmail's attachment
limit is 25 MB. Opening a link needs a GitHub login with access to this
repository.

## Notes

- Flutter version is pinned in the workflow (`FLUTTER_VERSION`). Change it
  there when the project upgrades.
- iOS allows plain-http API calls (`NSAllowsArbitraryLoads` in
  `ios/Runner/Info.plist`) and Android allows cleartext traffic, because the
  API is not on https yet. Remove both once it is.
