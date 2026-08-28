import mongoose from "mongoose";

const scheduleItemSchema = new mongoose.Schema(
  {
    code: { type: String, required: true },
    name: { type: String, required: true },
    dueAgeDays: { type: Number, required: true },
    dose: { type: String, default: "1" },
  },
  { _id: false }
);

const scheduleSchema = new mongoose.Schema(
  {
    version: { type: String, required: true, unique: true },
    source: { type: String, default: "IAP-inspired illustrative schedule" },
    items: { type: [scheduleItemSchema], default: [] },
  },
  { timestamps: true }
);

const recordSchema = new mongoose.Schema(
  {
    childId: { type: mongoose.Schema.Types.ObjectId, ref: "Child", required: true, index: true },
    vaccineCode: { type: String, required: true },
    name: { type: String, required: true },
    dueAt: { type: Date, required: true },
    status: { type: String, enum: ["upcoming", "completed", "skipped"], default: "upcoming" },
    completedAt: { type: Date, default: null },
    notes: { type: String, default: "" },
  },
  { timestamps: true }
);

recordSchema.index({ childId: 1, vaccineCode: 1 }, { unique: true });

export const VaccineSchedule =
  mongoose.models.VaccineSchedule || mongoose.model("VaccineSchedule", scheduleSchema);
export const VaccineRecord =
  mongoose.models.VaccineRecord || mongoose.model("VaccineRecord", recordSchema);

export function serializeVaccine(r) {
  return {
    code: r.vaccineCode,
    name: r.name,
    dueAt: r.dueAt.toISOString().slice(0, 10),
    status: r.status,
    completedAt: r.completedAt ? r.completedAt.toISOString().slice(0, 10) : null,
    notes: r.notes,
  };
}
