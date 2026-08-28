import { Router } from "express";
import { assertChildOwner } from "../../middleware/auth.js";
import { AppError } from "../../middleware/error.js";
import { Activity, serializeActivity } from "../activities/activity.model.js";
import { DailyPlan, serializePlan } from "./dailyPlan.model.js";
import { buildTasksForChild } from "./plan.service.js";

function todayISO(d = new Date()) {
  return d.toISOString().slice(0, 10);
}

export function createDailyPlanRouter({ requireAuth }) {
  const router = Router({ mergeParams: true });

  router.get("/daily-plan", requireAuth, async (req, res, next) => {
    try {
      const child = await assertChildOwner(req.params.id, req.user._id);
      const date = (req.query.date || todayISO()).toString();
      if (!/^\d{4}-\d{2}-\d{2}$/.test(date)) {
        throw new AppError(400, "VALIDATION", "date must be YYYY-MM-DD");
      }
      let plan = await DailyPlan.findOne({ childId: child._id, date });
      if (!plan) {
        const tasks = await buildTasksForChild(child, date);
        plan = await DailyPlan.create({ childId: child._id, date, tasks });
      }
      res.json({ plan: serializePlan(plan) });
    } catch (err) {
      next(err);
    }
  });

  router.post("/daily-plan/tasks/:taskId/complete", requireAuth, async (req, res, next) => {
    try {
      const child = await assertChildOwner(req.params.id, req.user._id);
      const date = (req.body?.date || req.query.date || todayISO()).toString();
      const plan = await DailyPlan.findOne({ childId: child._id, date });
      if (!plan) throw new AppError(404, "PLAN_NOT_FOUND", "Daily plan not found");
      const task = plan.tasks.find((t) => t.taskId === req.params.taskId);
      if (!task) throw new AppError(404, "TASK_NOT_FOUND", "Task not found");
      task.status = "done";
      task.completedAt = new Date();
      await plan.save();
      res.json({ plan: serializePlan(plan) });
    } catch (err) {
      next(err);
    }
  });

  return router;
}

export function createActivitiesRouter({ requireAuth }) {
  const router = Router();
  router.get("/:activityId", requireAuth, async (req, res, next) => {
    try {
      const activity = await Activity.findById(req.params.activityId);
      if (!activity) throw new AppError(404, "NOT_FOUND", "Activity not found");
      res.json({ activity: serializeActivity(activity) });
    } catch (err) {
      next(err);
    }
  });
  return router;
}
