# Maaki Diary Backend

Express + MongoDB API (JavaScript only).

## Quick start

```bash
cp .env.example .env
npm install
# MongoDB on mongodb://127.0.0.1:27017
npm run local
```

Fake auth: send `Authorization: Bearer dev`

## Scripts

- `npm run local` — watch mode with `AUTH_MODE=fake`
- `npm test` — Vitest + in-memory Mongo
- `npm run seed` — re-seed catalogs
