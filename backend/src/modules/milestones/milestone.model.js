import mongoose from "mongoose";

const milestoneSchema = new mongoose.Schema(
  {
    code: { type: String, unique: true, required: true },
    title: { type: String, required: true },
    area: {
      type: String,
      enum: ["social", "language", "motor", "cognitive", "sensory"],
      required: true,
    },
    ageMinWeeks: { type: Number, default: 0 },
    ageMaxWeeks: { type: Number, default: 260 },
    description: { type: String, default: "" },
  },
  { timestamps: true }
);

const progressSchema = new mongoose.Schema(
  {
    childId: { type: mongoose.Schema.Types.ObjectId, ref: "Child", required: true, index: true },
    milestoneId: { type: mongoose.Schema.Types.ObjectId, ref: "Milestone", required: true },
    achievedAt: { type: Date, default: Date.now },
  },
  { timestamps: true }
);

progressSchema.index({ childId: 1, milestoneId: 1 }, { unique: true });

export const Milestone =
  mongoose.models.Milestone || mongoose.model("Milestone", milestoneSchema);
export const MilestoneProgress =
  mongoose.models.MilestoneProgress || mongoose.model("MilestoneProgress", progressSchema);
