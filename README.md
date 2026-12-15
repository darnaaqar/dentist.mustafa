# Dr Mustafa

Arabic-first dental clinic app built with Flutter, with English and RTL/LTR support.

## Installable test build

The app starts in local sample mode by default. It uses a bundled clinic-service catalog and in-memory appointment requests; it does not initialize Firebase or transmit account data.

```sh
flutter pub get
flutter run
```

Build an installable test APK:

```sh
flutter build apk --release
```

The APK is located at `build/app/outputs/flutter-apk/app-release.apk`. This build is for device testing, not Play Store submission.

After the workflow runs on GitHub, open the repository's **Actions** tab, select the latest **Android Test APK** run, and download the `dr-mustafa-test-apk` artifact. Extract the ZIP on the Android phone and tap the APK to install; Android may ask you to allow installs from the browser or file manager used to open it. The artifact is retained for 90 days.

To build an APK that reads the new clinic profile and service catalog from Firebase without allowing account or appointment writes, configure these GitHub Actions secrets from the registered Android `google-services.json`: `FIREBASE_API_KEY`, `FIREBASE_APP_ID`, `FIREBASE_MESSAGING_SENDER_ID`, and `FIREBASE_PROJECT_ID`. Then use **Actions → Android Test APK → Run workflow → firebase-read-only** and download `dr-mustafa-firebase-read-only-apk`. Do not add a service-account key; the APK uses only client configuration and Firestore Security Rules.

## Firebase-enabled development

Firebase is initialized only when local sample mode is explicitly disabled. Keep the following file private and untracked (it is ignored by Git):

```json
{
  "FIREBASE_API_KEY": "...",
  "FIREBASE_APP_ID": "...",
  "FIREBASE_MESSAGING_SENDER_ID": "...",
  "FIREBASE_PROJECT_ID": "..."
}
```

Supply it as compile-time options:

```sh
flutter run --dart-define=DEMO_MODE=false --dart-define-from-file=firebase.local.json
```

Firebase data is scoped to `clinics/dr_mustafa`; patient profile records are in `users/{uid}`. The clinic profile and six active services were migrated from the retired catalog. Old appointment and contact-message records were not copied. The app expects profile fields (`nameAr`, `nameEn`, `specialtyAr`, `specialtyEn`, `taglineAr`, `taglineEn`, localized address/hours, and optional doctor details), active services in `clinics/dr_mustafa/services`, and authorized staff records in `clinics/dr_mustafa/admins/{uid}`. Service docs support bilingual names/descriptions/details/benefits, category IDs and localized section names, an `illustrationKey`, optional image URL, duration, and bilingual price label. Local sample mode remains the CI/default build mode.

Firebase options are client configuration, not authorization. `firestore.rules` and `firestore.indexes.json` were tested in the Emulator and deployed to the project. Legacy root collections are denied to clients; new reads/writes are scoped and ownership-checked. Admin records must be provisioned through a trusted administrative channel. Do not use the local sample build for Firebase writes.

## Checks

```sh
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```

GitHub Actions runs these checks and builds a test APK on pushes and pull requests.
It also runs Firestore rules unit tests against the local Firebase Emulator; those tests use only emulator data and never connect to the production project.

Run the Firestore rules tests locally with:

```sh
npm ci --prefix firestore-tests
npx --yes firebase-tools@14.8.0 emulators:exec --only firestore --project demo-dr-mustafa "sh firestore-tests/run-tests.sh"
```
