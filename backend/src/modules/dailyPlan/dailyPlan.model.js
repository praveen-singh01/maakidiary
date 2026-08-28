import mongoose from "mongoose";

const taskSchema = new mongoose.Schema(
  {
    taskId: { type: String, required: true },
    category: {
      type: String,
      enum: ["feeding", "brain", "play", "sleep", "health", "bonding"],
      required: true,
    },
    title: { type: String, required: true },
    subtitle: { type: String, default: "" },
    activityId: { type: mongoose.Schema.Types.ObjectId, ref: "Activity", default: null },
    status: { type: String, enum: ["pending", "done"], default: "pending" },
    completedAt: { type: Date, default: null },
  },
  { _id: false }
);

const dailyPlanSchema = new mongoose.Schema(
  {
    childId: { type: mongoose.Schema.Types.ObjectId, ref: "Child", required: true, index: true },
    date: { type: String, required: true },
    tasks: { type: [taskSchema], default: [] },
  },
  { timestamps: true }
);

dailyPlanSchema.index({ childId: 1, date: 1 }, { unique: true });

export const DailyPlan =
  mongoose.models.DailyPlan || mongoose.model("DailyPlan", dailyPlanSchema);

export function serializePlan(plan) {
  const done = plan.tasks.filter((t) => t.status === "done").length;
  return {
    id: String(plan._id),
    childId: String(plan.childId),
    date: plan.date,
    tasks: plan.tasks.map((t) => ({
      taskId: t.taskId,
      category: t.category,
      title: t.title,
      subtitle: t.subtitle,
      activityId: t.activityId ? String(t.activityId) : null,
      status: t.status,
      completedAt: t.completedAt ? t.completedAt.toISOString() : null,
    })),
    progress: { done, total: plan.tasks.length },
  };
}
