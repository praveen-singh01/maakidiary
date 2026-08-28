import { Router } from "express";
import { assertChildOwner } from "../../middleware/auth.js";
import { DailyPlan } from "../dailyPlan/dailyPlan.model.js";
import { GrowthMeasurement } from "../growth/growth.model.js";
import { MilestoneProgress } from "../milestones/milestone.model.js";

export function createReportsRouter({ requireAuth, requirePremium }) {
  const router = Router({ mergeParams: true });

  router.get("/reports/monthly", requireAuth, requirePremium, async (req, res, next) => {
    try {
      const child = await assertChildOwner(req.params.id, req.user._id);
      const month = (req.query.month || new Date().toISOString().slice(0, 7)).toString();
      if (!/^\d{4}-\d{2}$/.test(month)) {
        return res.status(400).json({ error: { code: "VALIDATION", message: "month must be YYYY-MM" } });
      }
      const prefix = month;
      const plans = await DailyPlan.find({
        childId: child._id,
        date: { $regex: `^${prefix}` },
      });
      let tasksDone = 0;
      let tasksTotal = 0;
      for (const p of plans) {
        tasksTotal += p.tasks.length;
        tasksDone += p.tasks.filter((t) => t.status === "done").length;
      }
      const growthCount = await GrowthMeasurement.countDocuments({
        childId: child._id,
        measuredAt: {
          $gte: new Date(`${prefix}-01`),
          $lt: new Date(new Date(`${prefix}-01`).setMonth(new Date(`${prefix}-01`).getMonth() + 1)),
        },
      });
      const milestonesAchieved = await MilestoneProgress.countDocuments({ childId: child._id });
      res.json({
        report: {
          month,
          childName: child.name,
          dailyPlanCompletion: { done: tasksDone, total: tasksTotal },
          growthLogsThisMonth: growthCount,
          milestonesAchieved,
          summary:
            tasksTotal === 0
              ? "No daily plans logged this month yet — open Home to start Today’s 6."
              : `You completed ${tasksDone} of ${tasksTotal} guided tasks this month. Keep the streak going!`,
        },
      });
    } catch (err) {
      next(err);
    }
  });

  return router;
}
