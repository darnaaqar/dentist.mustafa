# Dr Mustafa

Arabic-first dental clinic app built with Flutter, with English and RTL/LTR support.

## Demo build

The app starts in local Demo mode by default. Demo mode uses bundled sample clinic services and in-memory appointment requests; it does not initialize Firebase or transmit user data.

```sh
flutter pub get
flutter run
```

Build an installable demo APK:

```sh
flutter build apk --release
```

The APK is located at `build/app/outputs/flutter-apk/app-release.apk`. Demo builds are for product review only, not Play Store release.

After the workflow runs on GitHub, open the repository's **Actions** tab, select the latest **Demo APK** run, and download the `dr-mustafa-demo-apk` artifact. Extract the ZIP on the Android phone and tap the APK to install; Android may ask you to allow installs from the browser or file manager used to open it. The artifact is retained for 90 days.

## Firebase-enabled development

Firebase is initialized only when Demo mode is explicitly disabled. Keep the following file private and untracked (it is ignored by Git):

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

Firebase data is scoped to `clinics/dr_mustafa`; patient profile records are in `users/{uid}`. The app expects clinic profile fields (`nameAr`, `nameEn`, `specialtyAr`, `specialtyEn`, `taglineAr`, `taglineEn`, and optional `address`/`hours`), active services in `clinics/dr_mustafa/services`, and authorized staff records in `clinics/dr_mustafa/admins/{uid}`. Configure and test Firestore security rules before enabling real users. Demo mode must remain the CI/default build mode.

Firebase options are client configuration, not authorization. `firestore.rules` is a default-deny-oriented rules prototype and `firestore.indexes.json` defines required query indexes; review and test rules in the Firebase Emulator before any deployment. Admin records must be provisioned through a trusted administrative channel. Do not deploy rules or write production clinic data as part of a demo build.

## Checks

```sh
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```

GitHub Actions runs these checks and builds a Demo APK on pushes and pull requests.
It also runs Firestore rules unit tests against the local Firebase Emulator; those tests use only emulator data and never connect to the production project.

Run the Firestore rules tests locally with:

```sh
npm ci --prefix firestore-tests
npx --yes firebase-tools@14.8.0 emulators:exec --only firestore --project demo-dr-mustafa "sh firestore-tests/run-tests.sh"
```
