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

## Security rules and migration status

The inventory found these published rules:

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

These rules allowed public reads and writes across all collections, including appointment/contact data. After the owner confirmed the old app is retired and approved new scoped collections, the tested `firestore.rules` and `firestore.indexes.json` were deployed on 2026-12-15. Legacy root collections are now denied to clients; their documents were not deleted.

The new `clinics/dr_mustafa` profile and six services were populated from the old `settings`, `doctors`, and `services` sources. Legacy appointment records, contact messages, and gallery photos were not copied. The clinic and service image URLs were copied from their existing catalog/profile records. The migration did not print or modify appointment/contact values.

## Suggested integration plan

- New clients use only the scoped `clinics/dr_mustafa` profile and services, plus `users/{uid}` and `clinics/dr_mustafa/appointments/{appointmentId}` for new account data. The published rules deny legacy root paths.
- Keep old `Appointments` and `contact_messages` untouched; their personal data was not imported.
- The `gallery` collection is not imported or displayed. Before adding it, confirm rights/consent for every image, especially `before_after` items.
- The clinic-provided service list, wording/claims, prices/durations, support contact, and image permissions still need owner confirmation. Do not invent or seed them into production.
