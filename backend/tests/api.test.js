import { beforeAll, afterAll, beforeEach, describe, expect, it } from "vitest";
import mongoose from "mongoose";
import { MongoMemoryServer } from "mongodb-memory-server";
import request from "supertest";
import { createApp } from "../src/app.js";
import { createFakeIdentityVerifier } from "../src/modules/auth/firebase.js";
import { seedCatalogs } from "../src/data/seeds/catalog.js";

let mongod;
let app;

const env = {
  PORT: 4000,
  MONGODB_URI: "",
  NODE_ENV: "test",
  AUTH_MODE: "fake",
  FIREBASE_PROJECT_ID: "",
  ADMIN_EMAILS: "",
  adminEmails: [],
  CORS_ORIGINS: "*",
  PREMIUM_BYPASS: true,
  ASSISTANT_API_URL: "",
  ASSISTANT_API_KEY: "",
  RAZORPAY_KEY_ID: "",
  RAZORPAY_KEY_SECRET: "",
  RAZORPAY_WEBHOOK_SECRET: "",
};

const auth = { Authorization: "Bearer dev" };

beforeAll(async () => {
  mongod = await MongoMemoryServer.create();
  env.MONGODB_URI = mongod.getUri();
  await mongoose.connect(env.MONGODB_URI);
  await seedCatalogs();
  app = createApp({ env, identityVerifier: createFakeIdentityVerifier() });
}, 120000);

afterAll(async () => {
  await mongoose.disconnect();
  await mongod.stop();
});

beforeEach(async () => {
  const keep = new Set([
    "activities",
    "nutritionplans",
    "vaccineschedules",
    "milestones",
    "contentitems",
  ]);
  const collections = await mongoose.connection.db.collections();
  for (const c of collections) {
    if (!keep.has(c.collectionName)) {
      await c.deleteMany({});
    }
  }
});

describe("health", () => {
  it("GET /v1/health", async () => {
    const res = await request(app).get("/v1/health");
    expect(res.status).toBe(200);
    expect(res.body.ok).toBe(true);
  });
});

describe("auth + children + plan", () => {
  it("creates session, child, daily plan, completes task", async () => {
    const session = await request(app).post("/v1/session").set(auth);
    expect(session.status).toBe(200);
    expect(session.body.user.displayName).toBeTruthy();

    const childRes = await request(app).post("/v1/children").set(auth).send({
      name: "Aarav",
      dob: "2026-08-29",
      gender: "male",
      birthWeightKg: 3.1,
      deliveryType: "normal",
      location: "India",
    });
    expect(childRes.status).toBe(201);
    const childId = childRes.body.child.id;

    const planRes = await request(app).get(`/v1/children/${childId}/daily-plan`).set(auth);
    expect(planRes.status).toBe(200);
    expect(planRes.body.plan.tasks).toHaveLength(6);
    expect(planRes.body.plan.progress.total).toBe(6);

    const taskId = planRes.body.plan.tasks[0].taskId;
    const done = await request(app)
      .post(`/v1/children/${childId}/daily-plan/tasks/${taskId}/complete`)
      .set(auth)
      .send({});
    expect(done.status).toBe(200);
    expect(done.body.plan.progress.done).toBe(1);
  });

  it("rejects unauthenticated child create", async () => {
    const res = await request(app).post("/v1/children").send({ name: "X" });
    expect(res.status).toBe(401);
  });

  it("validates child payload", async () => {
    const res = await request(app).post("/v1/children").set(auth).send({ name: "X" });
    expect(res.status).toBe(400);
  });
});

describe("growth vaccines milestones assistant", () => {
  async function child() {
    const res = await request(app).post("/v1/children").set(auth).send({
      name: "Aarav",
      dob: "2026-02-01",
      gender: "male",
      birthWeightKg: 3.1,
    });
    return res.body.child.id;
  }

  it("logs growth", async () => {
    const id = await child();
    const res = await request(app).post(`/v1/children/${id}/growth`).set(auth).send({
      type: "weight",
      value: 6.4,
      unit: "kg",
      measuredAt: "2026-08-01",
    });
    expect(res.status).toBe(201);
    const list = await request(app).get(`/v1/children/${id}/growth`).set(auth);
    expect(list.body.latest.weight.value).toBe(6.4);
  });

  it("lists vaccines and completes one", async () => {
    const id = await child();
    const list = await request(app).get(`/v1/children/${id}/vaccines`).set(auth);
    expect(list.status).toBe(200);
    expect(list.body.upcoming.length).toBeGreaterThan(0);
    const code = list.body.upcoming[0].code;
    const patch = await request(app)
      .patch(`/v1/children/${id}/vaccines/${code}`)
      .set(auth)
      .send({ status: "completed" });
    expect(patch.status).toBe(200);
    expect(patch.body.vaccine.status).toBe("completed");
  });

  it("lists milestones", async () => {
    const id = await child();
    const res = await request(app).get(`/v1/children/${id}/milestones`).set(auth);
    expect(res.status).toBe(200);
    expect(res.body.milestones.length).toBeGreaterThan(0);
  });

  it("assistant replies with disclaimer", async () => {
    const id = await child();
    const res = await request(app)
      .post(`/v1/children/${id}/assistant/messages`)
      .set(auth)
      .send({ content: "7 month baby ko breakfast mein kya de sakte hain?" });
    expect(res.status).toBe(201);
    expect(res.body.message.content.toLowerCase()).toMatch(/ragi|porridge|banana|dal/);
    expect(res.body.message.disclaimer).toMatch(/pediatrician/i);
  });

  it("nutrition plan for 7 month old", async () => {
    const id = await child();
    const res = await request(app).get(`/v1/children/${id}/nutrition`).set(auth);
    expect(res.status).toBe(200);
    expect(res.body.plan.ageBand).toMatch(/6-8/);
  });
});
