import { Router } from "express";
import { assertChildOwner } from "../../middleware/auth.js";
import { AppError } from "../../middleware/error.js";
import { ageInWeeks } from "../children/child.model.js";
import { Milestone, MilestoneProgress } from "./milestone.model.js";

export function createMilestonesRouter({ requireAuth }) {
  const router = Router({ mergeParams: true });

  router.get("/milestones", requireAuth, async (req, res, next) => {
    try {
      const child = await assertChildOwner(req.params.id, req.user._id);
      const weeks = ageInWeeks(child.dob);
      const area = req.query.area;
      const filter = {
        ageMinWeeks: { $lte: weeks + 8 },
        ageMaxWeeks: { $gte: Math.max(0, weeks - 4) },
      };
      if (area) filter.area = area;
      const milestones = await Milestone.find(filter).sort({ ageMinWeeks: 1 });
      const progress = await MilestoneProgress.find({ childId: child._id });
      const achieved = new Set(progress.map((p) => String(p.milestoneId)));
      res.json({
        ageWeeks: weeks,
        milestones: milestones.map((m) => ({
          id: String(m._id),
          code: m.code,
          title: m.title,
          area: m.area,
          ageMinWeeks: m.ageMinWeeks,
          ageMaxWeeks: m.ageMaxWeeks,
          description: m.description,
          achieved: achieved.has(String(m._id)),
        })),
      });
    } catch (err) {
      next(err);
    }
  });

  router.post("/milestones/:milestoneId/achieve", requireAuth, async (req, res, next) => {
    try {
      const child = await assertChildOwner(req.params.id, req.user._id);
      const milestone = await Milestone.findById(req.params.milestoneId);
      if (!milestone) throw new AppError(404, "NOT_FOUND", "Milestone not found");
      await MilestoneProgress.findOneAndUpdate(
        { childId: child._id, milestoneId: milestone._id },
        { achievedAt: new Date() },
        { upsert: true, new: true }
      );
      res.json({ ok: true, milestoneId: String(milestone._id) });
    } catch (err) {
      next(err);
    }
  });

  return router;
}
