import mongoose from "mongoose";

const growthSchema = new mongoose.Schema(
  {
    childId: { type: mongoose.Schema.Types.ObjectId, ref: "Child", required: true, index: true },
    type: { type: String, enum: ["weight", "height", "head"], required: true },
    value: { type: Number, required: true },
    unit: { type: String, required: true },
    measuredAt: { type: Date, required: true },
    note: { type: String, default: "" },
  },
  { timestamps: true }
);

growthSchema.index({ childId: 1, type: 1, measuredAt: -1 });

export const GrowthMeasurement =
  mongoose.models.GrowthMeasurement || mongoose.model("GrowthMeasurement", growthSchema);

/** Simplified WHO-inspired boys weight approx at months (kg) — illustrative only */
export const REF_WEIGHT_KG = [
  3.3, 4.5, 5.6, 6.4, 7.0, 7.5, 7.9, 8.3, 8.6, 8.9, 9.2, 9.4, 9.6,
];

export function serializeMeasurement(m) {
  return {
    id: String(m._id),
    type: m.type,
    value: m.value,
    unit: m.unit,
    measuredAt: m.measuredAt.toISOString(),
    note: m.note,
  };
}
