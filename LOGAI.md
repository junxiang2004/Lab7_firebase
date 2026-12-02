# LOGAI — Lab 7

- Date: 2026-12-02 (Asia/Kuala_Lumpur)
- Task: Firebase Authentication and Cloud Firestore service CRUD.
- Tool: OpenAI Codex.
- User request: Build the lab in the simplest way, prepare the code first, then guide Firebase setup.
- AI output used: Flutter pages, Firebase configuration loader, validators/error messages, Firestore rules, tests, CI workflow and setup notes.
- Implementation choices: four pages; direct Firebase SDK calls; one shared create/edit dialog; setState for loading states; StreamBuilder for auth and live data; per-user service collections.
- Verification: flutter analyze has no issues; six mock-based widget tests pass. Web compilation passed.
- Limits: No Firebase project exists yet. Live registration, login, database operations, restart persistence and published security rules remain to be verified after setup. GitHub CI has not run on a remote repository.
- Security rule test limitation: the fake rule engine does not fully support these Firestore rules. Validate them with the Firebase Rules Playground after publishing.

## Student review and refinement

To be completed by the student: review the code, record any personal changes and explain why they were made. Do not claim manual review or real Firebase verification before doing it.

## 2026-12-03 — Simpler classroom-style interface

- User request: keep the app simple and less like a polished product template; check the lab requirements again.
- Changes: removed promotional copy, decorative avatars and large form cards; used a plain teal AppBar, ordinary outlined fields and rectangular buttons; made Edit and Delete visible on service cards.
- Logic check: Firebase initialization, authentication, form validation, CRUD and logout methods are unchanged.
- Verification: existing mock-based tests and Web compilation are rerun after the UI changes. Live Firebase registration and CRUD still require user testing; GitHub/PDF submission is not yet complete.

## 2026-12-03 — Startup configuration helper

- Issue: starting Flutter without --dart-define-from-file showed the setup screen even though the local Firebase configuration was complete.
- Change: added Start-ServiceHub.cmd to launch Chrome with the local configuration and stable port 7357; no Firebase values are embedded in the launcher.
- Scope: application code and cloud data are unchanged.
