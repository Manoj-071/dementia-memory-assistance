# Smriti — SIH26003

AI-based cognitive gaming and memory-assistance platform for elderly dementia patients in
India's North Eastern Region. See `docs/` for the full problem context, positioning, and
module specs — read those before changing scope on anything here.

## Stack

- **Frontend** — Flutter/Dart: Patient module (teammate) · ASHA module · Caregiver module
- **Backend** — FastAPI/Python: REST + JWT auth + sync service
- **Data** — SQLite (on-device, source of truth offline) · PostgreSQL (cloud) · Redis (cache) · Firebase (push)

## Repo layout

```
backend/    FastAPI app — see backend/README.md to run it
frontend/   Flutter app — see frontend/README.md to run it (needs Flutter SDK)
docs/       Spec docs: problem context, novelty/positioning, tech stack, ASHA + caregiver specs
```

## Status

On `feature/asha-caregiver`: backend is a working FastAPI skeleton (verified running
locally against Python 3.14). ASHA and Caregiver Flutter modules are built out per their
specs and verified running end-to-end on web (Flutter 3.27.1) — full session
lifecycle (schedule → run → mark responses → complete → summary), reminders with voice
record/playback and live adherence tracking, and actionable alerts, all persisting
across a restart via `LocalStore` (shared_preferences today, standing in for the
on-device sqflite store called for in the tech-stack doc). Not yet wired to the backend.
See `frontend/README.md` and `backend/README.md` for exactly what's left.
