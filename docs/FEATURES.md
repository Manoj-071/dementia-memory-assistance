# Features implemented — feature/asha-caregiver

Scope: backend skeleton + the ASHA and Caregiver Flutter modules (Patient module is the
teammate's, tracked separately). Everything below has been run and verified live, not
just written — see `frontend/README.md` / `backend/README.md` for how to run it yourself.

## Backend (FastAPI)

- JWT auth (`/api/auth/login`)
- Patients: list / create / get (`/api/patients`)
- Sessions, Reminders, Sync REST routes matching the data model in the tech-stack/ASHA/
  caregiver spec docs
- SQLAlchemy models: User, Patient, CareSession, ResponseRecord, Reminder, ReminderAck
- Verified running locally against Python 3.14 (`/api/health`, Swagger docs at `/docs`)

## ASHA module

- **Today's Sessions** — only today's, split into upcoming and "Done today"; group is the
  default, solo/outreach one tap away rather than a separate primary flow
- **New session** — group/solo/outreach type, multi-select patients, time picker
- **In-session marking** — three-way response per patient per round (Independent /
  Needed a hint / No response), large tap targets for live use on a shared tablet.
  Submitting a round is guarded against double-taps
- **Mark a session missed** — feeds the roster's missed count and the caregiver's
  attendance figures
- **End session → Session Summary** — per-patient round tallies shown immediately, with
  any trend flag inline; no report-writing afterward
- **Patient onboarding + baseline capture** — register an elder and capture the personal
  reaction/error/hint readings every later session is scored against. Someone onboarded
  without a baseline is shown as "No baseline" rather than silently scored against nothing
- **Own-baseline trend flagging** — compares her recent assisted rounds against *her own*
  onboarding baseline (or her own earlier rounds if none was captured) and flags sustained
  drift. Assisted and independent play are never pooled. Always phrased as a trend to
  review, never a diagnosis
- **My Patients** — roster sorted so anyone flagged or missing sessions rises to the top;
  real baseline values, missed-session count, and assisted/independent-labelled history
- **Sync** — offline outbox (queued → syncing → synced), reconnect-and-drain
- **Persistence** — patients, sessions, response records, and the sync outbox all survive
  an app restart

## Caregiver module

- **Dashboard** — every figure derived from real records, with an action attached to each:
  "Flag to ASHA" for missed sessions, "Review" for falling adherence, "Open Alerts" for
  open flags. Metrics with no data yet read "—", not a flattering default
- **Adherence by reminder type** — medicine / hydration / activity / appointment, worst
  first, so one slipping category isn't hidden inside a healthy-looking average
- **Family vs ASHA-as-caregiver-of-record** — a real field on the caregiver record, not an
  assumption that every elder has family. The dashboard reframes itself for each, and the
  role is switchable so both are demonstrable
- **Reminders** — create reminders across all four PS-named categories with a schedule
- **Voice clips** — record a real clip (mic), preview it before saving, and **reuse a
  previously recorded clip** on later reminders instead of re-recording (novelty claim #6,
  actually implemented rather than described)
- **Live adherence** — "Mark taken" / "Mark missed" (standing in for the elder-side ack
  arriving via sync) updates that reminder's rate immediately
- **Alerts** — the same trend flags the ASHA module raises, with "Mark reviewed"; each
  carries an explicit "not a diagnosis" line
- **Weekly digest** — real seven-day window, attendance, per-type breakdown, and highlights
  generated from what actually happened
- **Persistence** — reminders, acknowledgement history, alerts, caregiver role, and the
  recorded-clip library all survive an app restart

## Cross-cutting

- Dev-only role picker as the app's entry point, standing in for real JWT login until
  that's wired up
- Local persistence via `LocalStore` (shared_preferences today) — a deliberate stand-in
  for the on-device SQLite store called for in the tech-stack doc; swapping the storage
  backend later won't touch any screen code
- A shared `AlertStore` both modules read, so a flag raised while running a session
  actually reaches the caregiver's dashboard instead of the two sides disagreeing
- Screens rebuild from repository change streams, so finishing work in one panel updates
  the others rather than leaving stale figures on screen
- 17 passing tests (scoring rules and widget flows); `flutter analyze` clean
- Verified end-to-end in a live browser run, not just compiled

## Not done yet

- Not wired to the backend (frontend is still local-only)
- No real on-device SQLite (see LocalStore note above)
- Baseline *measurement* is stubbed — the readings should come from the patient game
  module instrumenting a real play session, which is the other teammate's work. The
  capture flow, the readings, and everything scored against them are real; only the
  source of the three numbers stands in, and the screen says so
- The trend rule is a deliberate, explainable threshold, not a learned model. It is the
  right shape (own-baseline drift, assisted-only) but the adaptive engine proper is still
  to come
- No Redis, Firebase push, or Alembic migrations on the backend
- No localization — UI text is hardcoded English, so the content-pack story from the
  tech-stack doc isn't demonstrable yet
