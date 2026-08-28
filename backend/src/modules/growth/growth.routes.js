import { Router } from "express";
import { z } from "zod";
import { assertChildOwner } from "../../middleware/auth.js";
import { AppError } from "../../middleware/error.js";
import {
  GrowthMeasurement,
  REF_WEIGHT_KG,
  serializeMeasurement,
} from "./growth.model.js";
import { ageInMonths } from "../children/child.model.js";

const createSchema = z.object({
  type: z.enum(["weight", "height", "head"]),
  value: z.number().positive(),
  unit: z.string().min(1),
  measuredAt: z.string().datetime().or(z.string().regex(/^\d{4}-\d{2}-\d{2}/)),
  note: z.string().max(500).optional(),
});

export function createGrowthRouter({ requireAuth }) {
  const router = Router({ mergeParams: true });

  router.get("/growth", requireAuth, async (req, res, next) => {
    try {
      const child = await assertChildOwner(req.params.id, req.user._id);
      const type = req.query.type;
      const filter = { childId: child._id };
      if (type) filter.type = type;
      const items = await GrowthMeasurement.find(filter).sort({ measuredAt: 1 });
      const latestByType = {};
      for (const t of ["weight", "height", "head"]) {
        const last = [...items].reverse().find((i) => i.type === t);
        if (last) latestByType[t] = serializeMeasurement(last);
      }
      const months = ageInMonths(child.dob);
      const refWeight = REF_WEIGHT_KG[Math.min(months, REF_WEIGHT_KG.length - 1)];
      res.json({
        measurements: items.map(serializeMeasurement),
        latest: latestByType,
        reference: {
          note: "Illustrative reference curves for visualization only — not a diagnosis.",
          weightKgByMonth: REF_WEIGHT_KG,
          suggestedDiscussPediatrician:
            latestByType.weight &&
            Math.abs(latestByType.weight.value - refWeight) / refWeight > 0.25,
        },
        message: "Growth trend is for tracking only. Discuss concerns with your pediatrician.",
      });
    } catch (err) {
      next(err);
    }
  });

  router.post("/growth", requireAuth, async (req, res, next) => {
    try {
      const child = await assertChildOwner(req.params.id, req.user._id);
      const body = createSchema.parse(req.body);
      const defaults = { weight: "kg", height: "cm", head: "cm" };
      const m = await GrowthMeasurement.create({
        childId: child._id,
        type: body.type,
        value: body.value,
        unit: body.unit || defaults[body.type],
        measuredAt: new Date(body.measuredAt),
        note: body.note || "",
      });
      res.status(201).json({ measurement: serializeMeasurement(m) });
    } catch (err) {
      if (err.name === "ZodError") {
        return next(new AppError(400, "VALIDATION", err.issues.map((e) => e.message).join("; ")));
      }
      next(err);
    }
  });

  return router;
}
