# Google Play release readiness

The current GitHub APK is a sideloadable test build. It is not a Play Store release: it uses local in-memory sample data and debug signing.

## Implemented in the app/repository

- Android compile/target SDK 36.
- Existing Android application ID retained: `com.drmustafa.Dr_Mustafa`.
- Android manifest currently requests only Internet access; review merged plugin permissions during the final build.
- Patient account can be deleted in-app. The app deletes that user's Firestore profile and appointment documents before deleting the Firebase Authentication account.
- In-app privacy/data summary describes current account and appointment fields, Firebase services, and the deletion flow.
- Firestore rules are tested against the Emulator; they have not been deployed to production.
- No Analytics or advertising package is directly included by the app.

## Required before Play submission

- **Real clinic details:** legal/business name, support contact, country/jurisdiction, address, hours, actual service catalog and any prices/durations.
- **Public privacy policy:** publish a reviewed policy at a stable HTTPS URL, add that URL to the app and Play Console, and ensure it matches the final SDK/data behavior and local law.
- **External account deletion:** publish an HTTPS page or request flow that lets a user request account and associated data deletion outside the app; configure its URL in the app and Play Console. In-app deletion alone does not complete this requirement.
- **Data Safety and store declarations:** complete the Play Console form from the final dependency/build audit; also set content rating, audience, ads, app access/reviewer credentials, and store listing.
- **Production Firebase setup:** confirm Email/Password Auth, provision clinic staff through a trusted path, review and deploy Firestore rules/indexes only after approval, and configure App Check/Play Integrity.
- **Signed release:** configure the owner's protected upload key, build and verify a release AAB, then enroll in Play App Signing. Never commit the key.
- **Store validation:** verify package ID and version, target SDK policy at upload time, screenshots, icon/listing assets, accessibility, and closed-testing requirements for the developer account.

Do not mark the app Play-ready until every required item above is verified. Do not seed invented clinic information or production records.
