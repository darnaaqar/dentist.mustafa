# Existing Firebase data inventory

Read-only inventory of project `dr-mustafa-1f25a`, database `(default)` in `nam5`, performed 2026-12-15. After the user chose a new scoped layout, one clinic profile and six catalog services were copied into it; legacy documents were not modified or deleted.

## Existing top-level collections

| Collection | Documents | Observed schema / use |
|---|---:|---|
| `services` | 6 | Bilingual titles and summaries/details/benefits, `icon`, `active`, `sort_order`, `image_url`. All six observed as active. Catalog includes whitening, clear aligners, digital implants, root canal, veneers/smile design, and cosmetic fillings/oral hygiene. |
| `settings` | 1 | Clinic name, slogans, address, working hours, public contact/social fields, logo URL, hero-image URL. Clinic profile fields, phone/WhatsApp, and image availability were used for the new scoped profile; social/email values were not migrated. |
| `doctors` | 1 | Bilingual name/title/about/qualifications, experience years, contact/social fields, image URL. Profile text, experience, and portrait were migrated; doctor phone/email/social values were not migrated. |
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

The new `clinics/dr_mustafa` profile and six services were populated from the old `settings`, `doctors`, and `services` sources. Legacy appointment records, contact messages, and gallery photos were not copied. The clinic/doctor portrait and service image URLs were copied from their existing profile/catalog records. Appointment/contact documents were sampled only for field names and types; their values were not inspected, printed, or migrated.

## Integration state and remaining checks

- New clients use only the scoped `clinics/dr_mustafa` profile and services, plus `users/{uid}` and `clinics/dr_mustafa/appointments/{appointmentId}` for new account data. The published rules deny legacy root paths.
- Keep old `Appointments` and `contact_messages` untouched; their personal data was not imported.
- The `gallery` collection is not imported or displayed. Before adding it, confirm rights/consent for every image, especially `before_after` items.
- Verify the imported service wording/medical claims, the address/hours, and service/doctor image permissions with the clinic before Play. Prices and durations were not present and were not invented.
- Provide the legal/business contact, support email, and jurisdiction for the public privacy policy and external deletion page. Do not invent these or claim Play readiness until verified.
