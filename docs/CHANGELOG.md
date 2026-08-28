# Changelog

## 2026-08-29 — Firebase CLI setup

- Created Firebase project **`nurturenest-maaki`**
- Registered Android / iOS / Web apps; debug SHA-1/SHA-256
- Enabled Google Sign-In IdP
- Generated `firebase_options.dart`, `google-services.json`, `GoogleService-Info.plist`
- Wired FlutterFire Gradle plugin + FCM bootstrap in `main.dart`
- Created Admin service account key under `backend/.secrets/` (gitignored)
- **Files:** `frontend/firebase.json`, `.firebaserc`, `lib/firebase_options.dart`, Android/iOS configs, READMEs
- **Result:** PASS (Auth Google enabled; run with `FIREBASE_CONFIGURED=true`)

## 2026-08-29 — TASK-002…029 (MVP implementation)

- **Changed:** Full Maaki Diary MVP — Flutter app + Node.js/MongoDB API
- **Files:** `frontend/**`, `backend/**`, `docs/**`, `README.md`, `.gitignore`
- **Tests:** Backend 9/9 PASS; Flutter 3/3 PASS; `flutter analyze` clean; debug APK built
- **Live smoke:** health, session, children, daily-plan, nutrition, assistant
- **Decisions:** MongoDB; JS-only backend; fake auth for local; curated AI KB; minSdk 23
- **Result:** PASS (local MVP)

## 2026-08-29 — TASK-001

- **Task:** Repository + Product Analysis + Development Plan
- **Files:** `docs/DEVELOPMENT_PLAN.md`, `docs/CHANGELOG.md`, `docs/TEST_REPORT.md`, `docs/BUGS.md`
- **Result:** PASS
