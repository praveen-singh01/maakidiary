import mongoose from "mongoose";

const activitySchema = new mongoose.Schema(
  {
    slug: { type: String, unique: true, required: true },
    title: { type: String, required: true },
    category: {
      type: String,
      enum: ["feeding", "brain", "play", "sleep", "health", "bonding"],
      required: true,
    },
    ageMinMonths: { type: Number, default: 0 },
    ageMaxMonths: { type: Number, default: 60 },
    durationMins: { type: Number, default: 5 },
    steps: { type: [String], default: [] },
    whyItMatters: { type: String, default: "" },
    locale: { type: String, default: "en" },
    premium: { type: Boolean, default: false },
  },
  { timestamps: true }
);

export const Activity =
  mongoose.models.Activity || mongoose.model("Activity", activitySchema);

export function serializeActivity(a) {
  return {
    id: String(a._id),
    slug: a.slug,
    title: a.title,
    category: a.category,
    ageMinMonths: a.ageMinMonths,
    ageMaxMonths: a.ageMaxMonths,
    durationMins: a.durationMins,
    steps: a.steps,
    whyItMatters: a.whyItMatters,
    premium: a.premium,
  };
}
