import mongoose from "mongoose";

const dietSchema = new mongoose.Schema(
  {
    vegetarian: { type: Boolean, default: true },
    eggAllowed: { type: Boolean, default: false },
    allergies: { type: [String], default: [] },
    cuisineRegion: {
      type: String,
      enum: ["north_indian", "south_indian", "gujarati", "bengali", "other"],
      default: "north_indian",
    },
  },
  { _id: false }
);

const childSchema = new mongoose.Schema(
  {
    userId: { type: mongoose.Schema.Types.ObjectId, ref: "User", required: true, index: true },
    name: { type: String, required: true, trim: true },
    dob: { type: Date, required: true },
    gender: { type: String, enum: ["male", "female", "other"], required: true },
    birthWeightKg: { type: Number, required: true, min: 0.5, max: 8 },
    deliveryType: { type: String, enum: ["normal", "c_section", "other"], default: "normal" },
    location: { type: String, default: "India" },
    diet: { type: dietSchema, default: () => ({}) },
  },
  { timestamps: true }
);

export const Child = mongoose.models.Child || mongoose.model("Child", childSchema);

export function ageInMonths(dob, now = new Date()) {
  const d = new Date(dob);
  let months = (now.getFullYear() - d.getFullYear()) * 12 + (now.getMonth() - d.getMonth());
  if (now.getDate() < d.getDate()) months -= 1;
  return Math.max(0, months);
}

export function ageInWeeks(dob, now = new Date()) {
  const ms = now.getTime() - new Date(dob).getTime();
  return Math.max(0, Math.floor(ms / (7 * 24 * 60 * 60 * 1000)));
}

export function serializeChild(child) {
  const months = ageInMonths(child.dob);
  const weeks = ageInWeeks(child.dob);
  return {
    id: String(child._id),
    name: child.name,
    dob: child.dob.toISOString().slice(0, 10),
    gender: child.gender,
    birthWeightKg: child.birthWeightKg,
    deliveryType: child.deliveryType,
    location: child.location,
    diet: child.diet,
    ageMonths: months,
    ageWeeks: weeks,
    ageLabel: months < 1 ? `${weeks} weeks` : `${months} months`,
  };
}
