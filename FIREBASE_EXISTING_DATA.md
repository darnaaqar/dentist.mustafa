# Existing Firebase data inventory

Read-only inventory of project `dr-mustafa-1f25a`, database `(default)` in `nam5`, performed 2026-12-15. No records were created, changed, or deleted.

## Existing top-level collections

| Collection | Documents | Observed schema / use |
|---|---:|---|
| `services` | 6 | Bilingual titles and summaries/details/benefits, `icon`, `active`, `sort_order`, `image_url`. All six observed as active. Catalog includes whitening, clear aligners, digital implants, root canal, veneers/smile design, and cosmetic fillings/oral hygiene. |
| `settings` | 1 | Clinic name, slogans, address, working hours, public contact/social fields, logo URL, hero-image URL. Only non-contact profile fields and image availability were inspected. |
| `doctors` | 1 | Bilingual name/title/about/qualifications, experience years, contact/social fields, image URL. Only profile text/experience and image availability were inspected; contact values were not read. |
| `gallery` | 7 | Bilingual titles, category (`clinic`, `before_after`, `technology`), and image URL. Image URLs/contents were not read. Verify patient image consent before displaying `before_after` items. |
| `Appointments` | 1 | Field names/types indicate patient name, phone, device ID, notes, service, date/time, status, email, and timestamps. Only field names/types were inspected; no appointment values or document IDs were read. |
| `contact_messages` | 1 | Field names/types indicate name, phone, email, subject, message, preferred language, status, and timestamp. Only field names/types were inspected; no message values or document IDs were read. |

## Live security rules

The current published Firestore rules are:

```firestore
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if true;
    }
  }
}
```

This allows public reads and writes across all collections, including appointment/contact data. The current app's safer `firestore.rules` prototype has **not** been deployed. Do not connect patient writes or migrate existing data until a restrictive rules plan is tested and deployment compatibility with any old app/site is understood.

## Suggested integration plan

- Reuse existing `services`, `settings`, and `doctors` as read-only clinic catalog/profile sources after adapting their snake_case fields to the app model.
- Use `gallery` only after confirming the displayed images are authorized for app use, especially `before_after` images.
- Leave old `Appointments` and `contact_messages` untouched; do not import their personal data into the new app.
- Store new authenticated accounts and appointments in `users/{uid}` and `clinics/dr_mustafa/appointments/{appointmentId}` under restrictive rules, after verifying the old app/site can tolerate those rules.
- The clinic-provided service list, wording/claims, prices/durations, support contact, and image permissions still need owner confirmation. Do not invent or seed them into production.
