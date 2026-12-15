# Google Play release readiness

The GitHub sample APK and the separate Firebase read-only APK are sideloadable test builds, not Play Store releases; they use test signing. The read-only Firebase APK can browse the new scoped clinic profile and six service records but cannot create accounts or appointment requests.

## Implemented in the app/repository

- Android compile/target SDK 36.
- Existing Android application ID retained: `com.drmustafa.Dr_Mustafa`.
- Android manifest currently requests only Internet access; review merged plugin permissions during the final build.
- Patient account can be deleted in-app. The app deletes that user's Firestore profile and appointment documents before deleting the Firebase Authentication account.
- In-app privacy/data summary describes current account and appointment fields, Firebase services, and the deletion flow.
- Scoped Firestore rules and indexes are tested against the Emulator and deployed. Legacy root collections are denied to clients; their records remain stored but are not used by the new app.
- No Analytics or advertising package is directly included by the app.

## Required before Play submission

- **Verify imported clinic details:** the old settings/profile and six old service records were copied into the new scope; confirm legal/business name, country/jurisdiction, address/hours, medical claims, image rights, and the current service list. Prices/durations were absent and were not invented.
- **Support contact:** add and verify the clinic's support email/contact before policy and deletion pages are published.
- **Public privacy policy:** publish a reviewed policy at a stable HTTPS URL, add that URL to the app and Play Console, and ensure it matches the final SDK/data behavior and local law.
- **External account deletion:** publish an HTTPS page or request flow that lets a user request account and associated data deletion outside the app; configure its URL in the app and Play Console. In-app deletion alone does not complete this requirement.
- **Data Safety and store declarations:** complete the Play Console form from the final dependency/build audit; also set content rating, audience, ads, app access/reviewer credentials, and store listing.
- **Production Firebase setup:** confirm Email/Password Auth, provision the doctor's staff UID through a trusted path, review imported clinic/service claims, and configure App Check/Play Integrity.
- **Signed release:** configure the owner's protected upload key, build and verify a release AAB, then enroll in Play App Signing. Never commit the key.
- **Store validation:** verify package ID and version, target SDK policy at upload time, screenshots, icon/listing assets, accessibility, and closed-testing requirements for the developer account.

Do not mark the app Play-ready until every required item above is verified. Do not seed invented clinic information or production records.
