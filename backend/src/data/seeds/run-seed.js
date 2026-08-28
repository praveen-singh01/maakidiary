import mongoose from "mongoose";
import { readEnv } from "../../config/env.js";
import { seedCatalogs } from "./catalog.js";

const env = readEnv();
await mongoose.connect(env.MONGODB_URI);
await seedCatalogs();
console.info("Seed complete");
await mongoose.disconnect();
