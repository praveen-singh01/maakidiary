# Maaki Diary

Science-backed parenting companion for India's parents (0–5 years).  
**Har din, bachche ke development ke liye kya karein?**

Stack: **Flutter** · **Node.js (JavaScript)** · **MongoDB** · **Firebase** · **Razorpay**

## Production

| Layer | URL / note |
|-------|------------|
| API | https://maa.yaaro.online |
| Health | https://maa.yaaro.online/v1/health |
| App defaults | Firebase Google Sign-In + production API (no dart-defines required) |
| EC2 PM2 | `maakidiary-api` on `:4001` (nginx → HTTPS) |

```bash
cd frontend
flutter pub get
flutter run
# release
flutter build apk --release
flutter build appbundle --release
```

## Layout

| Path | Role |
|------|------|
| `frontend/` | Flutter Android/iOS app |
| `backend/` | Express + MongoDB API |
| `docs/` | Development plan, changelog, tests, bugs |

## Local development

### Backend

```bash
cd backend
cp .env.example .env
npm install
npm run local   # AUTH_MODE=fake, port 4000 by default in .env.example
```

### Frontend (local fake auth)

```bash
cd frontend
flutter run \
  --dart-define=API_BASE_URL=http://10.0.2.2:4001 \
  --dart-define=FIREBASE_CONFIGURED=false
```

## Docs

See [`docs/DEVELOPMENT_PLAN.md`](docs/DEVELOPMENT_PLAN.md) and [`frontend/README.md`](frontend/README.md).
