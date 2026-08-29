# Smriti frontend (Flutter)

Patient module is owned by a teammate (see `lib/modules/patient/` — stub only here).
This tree focuses on the **ASHA** and **Caregiver** modules.

## Setup

Flutter SDK is required and is **not** installed in the environment this was scaffolded in,
so none of this has been run yet. Only `pubspec.yaml` and `lib/` were hand-written here —
the platform folders (`android/`, `ios/`, etc.) that `flutter create` normally generates
don't exist yet, so you need to generate them once you have the SDK installed:

```bash
cd frontend
flutter create .        # generates android/ ios/ etc. in place, keeps lib/ and pubspec.yaml as-is
flutter pub get
flutter run
```

The app opens on a dev-only role picker (`lib/main.dart`) so you can jump straight into
either module without a real login flow — swap that for real JWT auth against the backend
once that's ready.

## Structure

```
lib/
  core/           # theme, API base URL, shared models (Patient, CareSession, Reminder, ...)
  modules/
    patient/      # placeholder — teammate's module
    asha/         # Today's Sessions / My Patients / Sync (see docs/claude_SIH26003-04-asha-dashboard-spec.md)
    caregiver/    # Dashboard / Reminders / Alerts / Digest (see docs/claude_SIH26003-05-caregiver-dashboard-spec.md)
```

Each module currently uses an in-memory mock repository (`data/*_repository.dart`) seeded
with demo data, standing in for the real flow: **SQLite on-device (source of truth while
offline) → sync service → PostgreSQL**. Swap the repository's internals for real SQLite
(`sqflite`, already in `pubspec.yaml`) + HTTP calls to the backend without changing the
screens that consume it.

## Known gaps / next steps

- No real SQLite persistence yet — mock repos reset on app restart.
- No real audio recording persistence — `record` package is wired into the new-reminder
  flow but the clip isn't uploaded or played back anywhere yet (`audioplayers` is in
  `pubspec.yaml` for that).
- No photo-tile / voice-first elder login — out of scope here, that's the Patient module.
- No localization — all UI text is hardcoded English; content-pack-driven language
  switching per the tech-stack doc isn't built yet.
