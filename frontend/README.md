# Smriti frontend (Flutter)

Patient module is owned by a teammate (see `lib/modules/patient/` — stub only here).
This tree focuses on the **ASHA** and **Caregiver** modules.

## Setup

```bash
cd frontend
flutter create .        # generates android/ ios/ etc. in place, keeps lib/ and pubspec.yaml as-is
flutter pub get
flutter run
```

`web/` is already generated and committed, so `flutter run -d chrome` works right away
without the `flutter create .` step; you only need that step for a native target
(Android/iOS/Windows/etc.) that hasn't been generated yet. Verified running end-to-end
against Flutter 3.27.1 on web as of 2026-08-29 (session flow, persistence, reminders,
alerts — see below).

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

Each module's repository (`data/*_repository.dart`) persists to `LocalStore`
(`core/local_db/local_store.dart`) — real cross-restart persistence today via
shared_preferences' JSON storage, standing in for the real on-device SQLite store
(`sqflite`, already in `pubspec.yaml`) described in the tech-stack doc. Swap that one
class's internals for a sqflite-backed implementation once building specifically
against Android/iOS; nothing else needs to change.

## What's actually implemented (verified working, not just scaffolded)

- **ASHA**: schedule a group/solo/outreach session → live per-patient, per-round
  three-way marking (independent / hint / no response) → **End session** → a session
  summary screen with per-patient tallies → session shows as Completed on the list.
  A patient's trend flag is computed from her own last 6 responses (own-baseline, never
  population norms) once she has ≥3 logged — phrased as "review with...", never a
  diagnosis.
- **Caregiver**: create a reminder (medicine/hydration/activity/appointment), optionally
  record a voice clip (`record` package, works on web via MediaRecorder) or reuse a
  previously recorded one; play any recorded clip back (`audioplayers`) to preview it.
  "Mark taken" / "Mark missed" on a reminder simulates the elder-side ack arriving via
  sync and updates that reminder's adherence % live. Alerts can be marked reviewed.
  Dashboard tiles are tappable: low adherence jumps to Reminders, open alerts jumps to
  Alerts, missed sessions opens a "Flag to ASHA" confirmation.
- All of the above persists across a reload (real `LocalStore` writes, not just in-memory state).

## Known gaps / next steps

- `LocalStore` is shared_preferences today, not real on-device sqflite (see above) —
  fine for a single-device demo, but doesn't match the tech-stack doc's storage choice yet.
- No real backend wiring — everything runs against the local repositories; swapping in
  HTTP calls to the FastAPI backend (`../backend`) for sessions/reminders/sync is the
  next step once auth is ready.
- No photo-tile / voice-first elder login — out of scope here, that's the Patient module.
- No localization — all UI text is hardcoded English; content-pack-driven language
  switching per the tech-stack doc isn't built yet.
- Seeded demo reminders' voice clips are placeholders (`seed://...`) with no real audio
  behind them — playback is disabled for those specifically; anything recorded through
  the app for real is fully playable.
