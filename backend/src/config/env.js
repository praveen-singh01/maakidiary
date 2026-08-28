import dotenv from "dotenv";
import { z } from "zod";

dotenv.config();

const schema = z.object({
  PORT: z.coerce.number().default(4000),
  MONGODB_URI: z.string().min(1),
  NODE_ENV: z.enum(["development", "test", "production"]).default("development"),
  AUTH_MODE: z.enum(["fake", "firebase"]).default("fake"),
  FIREBASE_PROJECT_ID: z.string().optional().default(""),
  ADMIN_EMAILS: z.string().optional().default(""),
  CORS_ORIGINS: z.string().optional().default("*"),
  PREMIUM_BYPASS: z
    .string()
    .optional()
    .default("false")
    .transform((v) => v === "true" || v === "1"),
  ASSISTANT_API_URL: z.string().optional().default(""),
  ASSISTANT_API_KEY: z.string().optional().default(""),
  RAZORPAY_KEY_ID: z.string().optional().default(""),
  RAZORPAY_KEY_SECRET: z.string().optional().default(""),
  RAZORPAY_WEBHOOK_SECRET: z.string().optional().default(""),
});

export function readEnv(raw = process.env) {
  const parsed = schema.safeParse(raw);
  if (!parsed.success) {
    const msg = parsed.error.issues.map((i) => `${i.path.join(".")}: ${i.message}`).join("; ");
    throw new Error(`Invalid environment: ${msg}`);
  }
  const env = parsed.data;
  env.adminEmails = env.ADMIN_EMAILS.split(",")
    .map((e) => e.trim().toLowerCase())
    .filter(Boolean);
  return env;
}
