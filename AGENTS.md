# Dr Mustafa project context

- Read `APP_PLAN.md` and `README.md` before changing app behavior, Firebase setup, or release workflows.
- Flutter app is Arabic-first with English support; preserve RTL/LTR, the Modern Bold navy/turquoise brand, and the supplied doctor image.
- Keep automatic CI APKs in local-only Demo mode. The owner authorized a separate manually dispatched Firebase-active APK for their own device. Never seed or write synthetic data to live Firebase. Use only clinic facts supplied by the owner.
- Google Play readiness is a release requirement. Do not call the app store-ready until a signed AAB, privacy policy and account-deletion URL, Data Safety declarations, and clinic review details are complete. Current APKs are test builds.
- Do not commit Firebase config, API credentials, signing keys, or user data. Firebase settings are local/ignored; app data is scoped under `clinics/dr_mustafa`.
- Local Flutter may be older than the project's required SDK. GitHub Actions is the authoritative Flutter 3.50.3 build/test path; inspect the newest run before sharing an APK.
- Before ending substantial work, update `APP_PLAN.md` with verified progress and blockers. Use the `handoff` skill when the session needs an explicit continuation note.
