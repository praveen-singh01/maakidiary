import mongoose from "mongoose";
import { readEnv } from "./config/env.js";
import { createApp } from "./app.js";
import {
  createFakeIdentityVerifier,
  createFirebaseIdentityVerifier,
} from "./modules/auth/firebase.js";
import { seedCatalogs } from "./data/seeds/catalog.js";

const env = readEnv();

const identityVerifier =
  env.AUTH_MODE === "firebase"
    ? createFirebaseIdentityVerifier(env.FIREBASE_PROJECT_ID)
    : createFakeIdentityVerifier();

await mongoose.connect(env.MONGODB_URI);
await seedCatalogs();

const app = createApp({ env, identityVerifier });
const server = app.listen(env.PORT, () => {
  console.info(`Maaki Diary API listening on :${env.PORT} (auth=${env.AUTH_MODE})`);
});

async function shutdown(signal) {
  console.info(`${signal} received; shutting down`);
  server.close(async () => {
    await mongoose.disconnect();
    process.exit(0);
  });
}

process.on("SIGTERM", () => void shutdown("SIGTERM"));
process.on("SIGINT", () => void shutdown("SIGINT"));
