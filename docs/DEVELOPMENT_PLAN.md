# Maaki Diary — Development Plan

**Product name:** Maaki Diary  
**Tagline:** Every Day. Every Step. Every Milestone.  
**Workspace:** `/Users/praveensingh/maakidiary`  
**Reference architecture:** [Khatushyam-superapp](https://github.com/praveen-singh01/Khatushyam-superapp.git)  
**Plan created:** 2026-08-29  
**Current task:** TASK-001 COMPLETE → proceed TASK-002

---

## 1. Product Overview

### What it is
Maaki Diary is a science-backed parenting companion for parents in India with children aged **0–5 years**. It answers one daily question: **“Aaj kya karna hai?”** — a personalized “Today’s 6” plan covering feeding, brain activity, play, sleep, health, and bonding.

### Who the users are
- **Primary:** New / early parents (India), Hindi + English
- **Secondary:** Caregivers (grandparents, babysitters) linked to a child profile

### Problem it solves
Sleep-deprived parents face information overload. Generic Western apps ignore Indian foods, IAP immunization schedules, and bilingual needs. Maaki Diary replaces article dumps with a short daily checklist plus growth, vaccines, nutrition, milestones, and a grounded AI assistant.

### Core value proposition
> Aapko parenting ki 1,000 cheezein yaad rakhne ki zarurat nahi. App aapko batayega ki aaj kya karna hai.

### Main user journeys
1. Sign in (Firebase Google) → create child profile → land on Today’s 6  
2. Complete / open an activity → mark done → progress updates  
3. View Indian meal plan → adjust preferences  
4. Log weight/height/HC → see growth chart  
5. View vaccination timeline → mark completed  
6. Ask AI assistant (EN/HI) → get curated guidance + “see doctor” boundaries  
7. Check milestones → mark achieved  
8. Explore courses / articles  
9. Manage profile, caregivers, reminders, settings  
10. Upgrade to Premium (Razorpay) for full plan / AI / nutrition / reports

### Business assumptions
| Tier | Price | Includes |
|------|-------|----------|
| Free | ₹0 | Child profile, growth tracking, basic milestones, vaccination reminders, limited activities |
| Premium | ₹199/mo or ₹999/yr | Personalized daily plan, nutrition plans, unlimited activities, AI assistant, advanced reports, multiple caregivers |

**Medical disclaimer:** App provides general guidance only — never diagnoses. Concerning growth / health prompts redirect to a pediatrician.

### Sources inspected
| Input | Status |
|-------|--------|
| `productask.md` | Inspected — product vision, Today’s 6, nutrition, growth, vaccines, AI, 0–5 stages, freemium |
| `masterpromt.md` | Inspected — staged delivery, JS-only backend, MongoDB, docs gates |
| UI PRD image (Maaki Diary / NurtureNest screens) | Inspected — 9 screens + design system + bottom nav |
| Khatushyam-superapp | Inspected — Flutter Riverpod + go_router, Firebase auth/FCM, Express + MongoDB + Razorpay patterns |

### Existing repo state
Workspace previously contained **only** `productask.md` and `masterpromt.md`. No Flutter/Node code yet. Greenfield build.

### Database decision
PRD image lists PostgreSQL; **user explicitly requires MongoDB**. Decision: **MongoDB via Mongoose** (aligned with reference repo). Documented here; not revisited unless requirements change.

### Tech stack (locked)
| Layer | Choice |
|-------|--------|
| Mobile | Flutter (Android primary; iOS-ready) |
| State / routing | flutter_riverpod + go_router |
| Backend | Node.js **JavaScript only** (Express) — no TypeScript |
| DB | MongoDB + Mongoose |
| Auth | Firebase Auth (Google Sign-In), ID token verification on API |
| Push | Firebase Cloud Messaging |
| Payments | Razorpay subscriptions (Premium) |
| AI | Curated knowledge base + LLM with hard medical guardrails (local/dev: rule-based stub + later OpenAI-compatible API) |

---

## 2. Product Requirements

### TASK / REQ IDs (functional)

#### REQ-001 — Authentication
- **Description:** Firebase Google Sign-In; local fake auth for development without Firebase.
- **Priority:** P0
- **Dependencies:** Firebase project (or fake mode)
- **Acceptance:** Sign in / out; Bearer ID token accepted by API; fake mode works offline for local demos
- **Testing:** Unit (auth service), API auth middleware tests, manual sign-in

#### REQ-002 — Child profile & onboarding
- **Description:** Capture baby name, DOB, gender, birth weight, delivery type, location/India region; optional diet prefs (veg, egg, allergies, cuisine).
- **Priority:** P0
- **Dependencies:** REQ-001
- **Acceptance:** Validation; persists; drives age-band personalization
- **Testing:** API validation tests; Flutter form widget tests

#### REQ-003 — Today’s 6 (Home)
- **Description:** Daily dashboard with date strip, six tasks, progress X/6, mark complete.
- **Priority:** P0
- **Dependencies:** REQ-002, content seed
- **Acceptance:** Age-appropriate tasks; progress persists per day; empty/loading/error states
- **Testing:** API daily-plan tests; widget tests; manual journey

#### REQ-004 — Activity detail
- **Description:** Activity screen with duration, steps, “Why it matters”, Start / Mark done.
- **Priority:** P0
- **Dependencies:** REQ-003
- **Acceptance:** Matches UI reference; completion syncs home progress
- **Testing:** Widget + API

#### REQ-005 — Nutrition guide
- **Description:** Age-band Indian meal plans, nutrient focus tags, preference-aware.
- **Priority:** P0
- **Dependencies:** REQ-002
- **Acceptance:** 6–8m example meals (ragi, dal-rice, banana); respects veg/egg/allergy flags
- **Testing:** Seed + API; Flutter screen

#### REQ-006 — Growth tracker
- **Description:** Log weight / height / head circumference; chart vs reference curves; non-diagnostic messaging.
- **Priority:** P0
- **Dependencies:** REQ-002
- **Acceptance:** CRUD measurements; chart tabs; pediatrician-safe copy
- **Testing:** API + widget

#### REQ-007 — Vaccination & health
- **Description:** India IAP-style schedule by age; upcoming/completed; mark done; reminders via FCM later.
- **Priority:** P0
- **Dependencies:** REQ-002
- **Acceptance:** Birth / 6w / 10w / 14w etc. entries; status updates
- **Testing:** Seed schedule + API

#### REQ-008 — AI Parent Assistant
- **Description:** Chat EN/HI; answers from curated base; separates general guidance vs see doctor.
- **Priority:** P1
- **Dependencies:** Premium gate (REQ-012), knowledge seed
- **Acceptance:** Sample Q&A works; medical disclaimer always present; no fabricated diagnosis
- **Testing:** API chat tests; UI chat screen

#### REQ-009 — Milestones
- **Description:** Checklist by age / area; mark achieved; optional alerts.
- **Priority:** P1
- **Dependencies:** REQ-002
- **Acceptance:** Age-filtered list; persistence
- **Testing:** API + widget

#### REQ-010 — Explore (courses & content)
- **Description:** Search, categories, recommended cards, top courses (seeded content).
- **Priority:** P2
- **Dependencies:** Content seed
- **Acceptance:** Browse/search works with seed data
- **Testing:** API list/search

#### REQ-011 — Profile & settings
- **Description:** Child summary; caregivers; reminders; medical records placeholder; settings; sign out.
- **Priority:** P1
- **Dependencies:** REQ-002
- **Acceptance:** Matches Profile UI; navigates to sub-screens
- **Testing:** Widget + manual

#### REQ-012 — Premium / entitlement
- **Description:** Free vs Premium gates; Razorpay monthly/yearly; entitlement endpoint.
- **Priority:** P1
- **Dependencies:** REQ-001
- **Acceptance:** Free features work without pay; premium endpoints return 402/403 when not entitled; local bypass for dev
- **Testing:** Entitlement API tests

#### REQ-013 — Push notifications
- **Description:** FCM for vaccine reminders and daily plan nudges.
- **Priority:** P2
- **Dependencies:** Firebase
- **Acceptance:** Token register; local fake mode no-op; documented setup
- **Testing:** Token API; manual with Firebase when configured

#### REQ-014 — Reports & insights
- **Description:** Monthly progress summary (premium).
- **Priority:** P2
- **Dependencies:** Growth, plan completion data
- **Acceptance:** Monthly report JSON + simple UI
- **Testing:** API generation test

---

## 3. UI/UX Specification

### Design system (from PRD image)
| Token | Value |
|-------|-------|
| Primary purple | `#6C63FF` / `#5B54E6` |
| Soft lavender bg | `#F5F3FF` |
| Coral / orange accents | Feeding, play |
| Mint / teal | Health, growth |
| Soft yellow | Sleep / bonding |
| Cards | High corner radius (~20–24), soft shadow |
| Buttons | Pill / large radius primary CTA |
| Typography | Friendly rounded sans (Plus Jakarta Sans / Nunito via google_fonts) |
| Mascot | Soft purple elephant family (asset placeholder OK initially) |

### Screens (design target)
1. **Home — Today’s Plan** — date picker, Today’s 6 cards, progress  
2. **Activity Detail** — illustration, duration, steps, why, CTAs  
3. **Nutrition Plan** — age selector, meals, nutrient tags  
4. **Growth Tracker** — W/H/HC tabs, chart, latest value  
5. **Vaccination** — Upcoming / Completed lists  
6. **AI Assistant** — chat bubbles EN/HI  
7. **Milestones** — By Age / By Area checklist  
8. **Explore** — search, categories, recommended, courses  
9. **Profile** — child card + menu list  

### Global navigation
Bottom nav (5): **Home | Growth | Explore | AI | Profile**

### States (every data screen)
Loading · Success · Empty · Error · Offline/network failure where applicable

### Onboarding (not fully shown in mockups; required by product text)
Welcome → Sign in → Child form → Diet prefs (optional) → Home

---

## 4. Application Architecture

### Monorepo layout
```
maakidiary/
  docs/
  frontend/          # Flutter app
  backend/           # Node.js Express (JavaScript)
  .gitignore
  README.md
```

### Flutter structure (feature-first, like Khatushyam)
```
frontend/lib/
  main.dart
  app.dart
  firebase_options.dart      # stub / generated
  core/
    config/
    network/
    theme/
    routing/
    widgets/
    mock/
  features/
    auth/
    onboarding/
    home/              # Today's 6
    activity/
    nutrition/
    growth/
    vaccination/
    assistant/
    milestones/
    explore/
    profile/
    subscription/
    shell/
```

- **State:** Riverpod  
- **Navigation:** go_router + StatefulShellRoute for bottom nav  
- **API:** Dio/http client with Bearer interceptor  
- **Local:** shared_preferences for flags; optional Hive later if needed  
- **Config:** `--dart-define` for `API_BASE_URL`, `FIREBASE_CONFIGURED`

### Backend structure (JS modules, mirror Khatushyam ports pattern)
```
backend/
  package.json
  .env.example
  src/
    server.js
    app.js
    config/env.js
    middleware/auth.js
    middleware/error.js
    modules/
      auth/
      children/
      dailyPlan/
      activities/
      nutrition/
      growth/
      vaccines/
      milestones/
      assistant/
      content/
      subscriptions/
      notifications/
    data/seeds/
  tests/
```

---

## 5. Database Design (MongoDB)

### Collections

**users**
- `_id`, `firebaseUid` (unique), `email`, `displayName`, `photoUrl`, `role` (`parent`|`admin`), `fcmTokens[]`, `premiumUntil`, `razorpayCustomerId`, `createdAt`, `updatedAt`

**children**
- `_id`, `userId`, `name`, `dob`, `gender`, `birthWeightKg`, `deliveryType`, `location`, `diet` `{ vegetarian, eggAllowed, allergies[], cuisineRegion }`, `createdAt`, `updatedAt`

**caregivers**
- `_id`, `childId`, `userId`, `role` (`parent`|`caregiver`), `invitedEmail`, `status`

**daily_plans**
- `_id`, `childId`, `date` (YYYY-MM-DD), `tasks[]` `{ taskId, category, title, activityId?, status, completedAt? }`, `progress` `{ done, total }`

**activities** (catalog)
- `_id`, `slug`, `title`, `category`, `ageMinMonths`, `ageMaxMonths`, `durationMins`, `steps[]`, `whyItMatters`, `locale`, `premium`

**nutrition_plans** (catalog)
- `_id`, `ageBand`, `cuisineRegion`, `vegetarian`, `meals[]` `{ slot, title, foods[], nutrients[] }`, `tips[]`

**growth_measurements**
- `_id`, `childId`, `type` (`weight`|`height`|`head`), `value`, `unit`, `measuredAt`, `note`

**vaccine_records**
- `_id`, `childId`, `vaccineCode`, `name`, `dueAt`, `status` (`upcoming`|`completed`|`skipped`), `completedAt`, `notes`

**vaccine_schedule** (catalog, versioned)
- `_id`, `version`, `items[]` `{ code, name, dueAgeDays, dose }`

**milestones** (catalog) + **milestone_progress**
- catalog: age range, area, title, description  
- progress: `childId`, `milestoneId`, `achievedAt`

**content_items**
- `_id`, `type` (`article`|`course`|`video`), `title`, `category`, `thumbnailUrl`, `body`, `premium`

**chat_threads** / **chat_messages**
- thread per child/user; messages with `role`, `content`, `citations[]`, `disclaimer`

**subscriptions** / **webhook_events**
- Razorpay subscription mirror + idempotent webhooks

### Indexes
- `users.firebaseUid` unique  
- `children.userId`  
- `daily_plans.childId + date` unique  
- `growth_measurements.childId + type + measuredAt`  
- `vaccine_records.childId + vaccineCode`

---

## 6. API Specification

Base: `/v1` (also mount `/api/v1` for parity with reference)

| Method | Path | Auth | Notes |
|--------|------|------|-------|
| GET | `/health` | Public | liveness |
| POST | `/auth/session` | Bearer | upsert user from Firebase token |
| GET | `/me` | Bearer | profile + entitlement |
| POST | `/children` | Bearer | create child |
| GET | `/children` | Bearer | list |
| GET/PATCH | `/children/:id` | Bearer | get/update |
| GET | `/children/:id/daily-plan?date=` | Bearer | Today’s 6 |
| POST | `/children/:id/daily-plan/tasks/:taskId/complete` | Bearer | mark done |
| GET | `/activities/:id` | Bearer | activity detail |
| GET | `/children/:id/nutrition?date=` | Bearer | meal plan |
| GET/POST | `/children/:id/growth` | Bearer | list / add measurement |
| GET | `/children/:id/vaccines` | Bearer | schedule + status |
| PATCH | `/children/:id/vaccines/:code` | Bearer | mark complete |
| GET | `/children/:id/milestones` | Bearer | list + progress |
| POST | `/children/:id/milestones/:id/achieve` | Bearer | mark |
| GET | `/content` | Bearer | explore list/search |
| POST | `/children/:id/assistant/messages` | Bearer+Premium | chat |
| GET | `/entitlement` | Bearer | premium status |
| POST | `/subscriptions/razorpay/monthly` | Bearer | start sub |
| POST | `/subscriptions/razorpay/yearly` | Bearer | start sub |
| POST | `/webhooks/razorpay` | Signature | webhook |
| POST | `/me/fcm-token` | Bearer | register push token |
| GET | `/children/:id/reports/monthly?month=` | Bearer+Premium | insights |

**Error shape:** `{ "error": { "code": "...", "message": "..." } }`  
**Status codes:** 200/201, 400, 401, 403, 402 (payment required), 404, 500

---

## 7. Security Requirements

- Firebase ID token verification (fake verifier in local mode)
- Ownership checks on all `childId` routes
- Premium gating middleware
- Input validation (zod or manual validators in JS)
- Helmet, CORS allowlist, rate limit on assistant
- No secrets in repo; `.env.example` only
- Medical disclaimer on assistant responses
- Sanitize user content lengths

---

## 8. Testing Strategy

### Backend
- Vitest + Supertest for health, auth, children, daily-plan, growth, vaccines
- Seed fixtures in-memory Mongo (mongodb-memory-server) or local Mongo test DB

### Flutter
- Unit: models, age calculator, entitlement
- Widget: Home task card, onboarding form, activity detail
- Integration later if device available

### Manual journeys
Documented in `docs/TEST_REPORT.md`

---

## 9. Development Tasks

| ID | Name | Status |
|----|------|--------|
| TASK-001 | Repository + Product Analysis + Development Plan | **COMPLETE** |
| TASK-002 | Monorepo scaffold (gitignore, README, folders) | **COMPLETE** |
| TASK-003 | Backend bootstrap (Express JS, env, health, tests) | **COMPLETE** |
| TASK-004 | Auth module (Firebase + fake) + user model | **COMPLETE** |
| TASK-005 | Children CRUD + onboarding API | **COMPLETE** |
| TASK-006 | Seed catalogs (activities, nutrition, vaccines, milestones, content) | **COMPLETE** |
| TASK-007 | Daily plan generation + complete task API | **COMPLETE** |
| TASK-008 | Growth measurements API | **COMPLETE** |
| TASK-009 | Vaccines API | **COMPLETE** |
| TASK-010 | Milestones API | **COMPLETE** |
| TASK-011 | Nutrition API | **COMPLETE** |
| TASK-012 | Content explore API | **COMPLETE** |
| TASK-013 | Assistant API (curated + disclaimer) | **COMPLETE** |
| TASK-014 | Entitlement + Razorpay stub + premium middleware | **COMPLETE** |
| TASK-015 | FCM token registration endpoint | **COMPLETE** |
| TASK-016 | Monthly report API | **COMPLETE** |
| TASK-017 | Flutter app scaffold (theme, router, shell, config) | **COMPLETE** |
| TASK-018 | Auth screens + providers (fake/Firebase) | **COMPLETE** |
| TASK-019 | Onboarding / child profile screens | **COMPLETE** |
| TASK-020 | Home Today’s 6 + activity detail | **COMPLETE** |
| TASK-021 | Growth screen | **COMPLETE** |
| TASK-022 | Nutrition screen | **COMPLETE** |
| TASK-023 | Vaccination screen | **COMPLETE** |
| TASK-024 | Milestones screen | **COMPLETE** |
| TASK-025 | Explore screen | **COMPLETE** |
| TASK-026 | AI Assistant screen | **COMPLETE** |
| TASK-027 | Profile + settings | **COMPLETE** |
| TASK-028 | Premium paywall + entitlement wiring | **COMPLETE** |
| TASK-029 | End-to-end verification + FINAL_REPORT | **COMPLETE** |

### TASK detail template (active tasks expanded below as executed)

#### TASK-001
- **Name:** Repository + Product Analysis + Development Plan  
- **Files:** `docs/DEVELOPMENT_PLAN.md`, `docs/CHANGELOG.md`, `docs/TEST_REPORT.md`, `docs/BUGS.md`  
- **Acceptance:** Plan complete; no major app code before this — **MET**  
- **Status:** COMPLETE

#### TASK-002
- **Name:** Monorepo scaffold  
- **Description:** Create repo root structure, `.gitignore`, README, empty `frontend/` + `backend/` placeholders ready for bootstrap  
- **Dependencies:** TASK-001  
- **Acceptance:** Folders exist; README documents stack and how to run; gitignore excludes secrets/node_modules/build  
- **Status:** NOT_STARTED

---

## 10. Technical risks

| Risk | Mitigation |
|------|------------|
| Medical liability / bad AI advice | Curated KB + hard refusals + disclaimer; no diagnosis |
| Vaccine schedule changes | Versioned `vaccine_schedule` catalog |
| WHO growth standards complexity | Ship simplified reference curves + soft messaging |
| Firebase not configured in CI | Fake auth / `FIREBASE_CONFIGURED=false` path |
| Node 18 vs reference Node 22 | Target Node ≥18; avoid bleeding-edge APIs |
| Scope creep (consultations, shop) | Out of MVP; documented as future |
| Reference backend is TypeScript | Reimplement in **plain JavaScript** per master prompt |

---

## 11. Out of scope (MVP)

- Live pediatrician / nutritionist video consult  
- In-app baby product shop  
- Full community social feed  
- iOS App Store release polish (code remains iOS-capable)  
- Admin CMS web app (seed scripts suffice for MVP)

---

## Progress log

- 2026-08-29: TASK-001 completed. Plan published. Next: TASK-002.
