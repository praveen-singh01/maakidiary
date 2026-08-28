import { Router } from "express";
import { assertChildOwner } from "../../middleware/auth.js";
import { AppError } from "../../middleware/error.js";
import {
  VaccineRecord,
  VaccineSchedule,
  serializeVaccine,
} from "./vaccine.model.js";

export async function ensureVaccineRecords(child) {
  const existing = await VaccineRecord.countDocuments({ childId: child._id });
  if (existing > 0) return;
  const schedule = await VaccineSchedule.findOne().sort({ createdAt: -1 });
  if (!schedule) return;
  const dob = new Date(child.dob);
  const docs = schedule.items.map((item) => ({
    childId: child._id,
    vaccineCode: item.code,
    name: item.name,
    dueAt: new Date(dob.getTime() + item.dueAgeDays * 24 * 60 * 60 * 1000),
    status: "upcoming",
  }));
  await VaccineRecord.insertMany(docs);
}

export function createVaccinesRouter({ requireAuth }) {
  const router = Router({ mergeParams: true });

  router.get("/vaccines", requireAuth, async (req, res, next) => {
    try {
      const child = await assertChildOwner(req.params.id, req.user._id);
      await ensureVaccineRecords(child);
      const records = await VaccineRecord.find({ childId: child._id }).sort({ dueAt: 1 });
      const upcoming = records.filter((r) => r.status === "upcoming").map(serializeVaccine);
      const completed = records.filter((r) => r.status === "completed").map(serializeVaccine);
      res.json({
        upcoming,
        completed,
        disclaimer: "Illustrative India-oriented schedule. Confirm with your pediatrician / IAP.",
      });
    } catch (err) {
      next(err);
    }
  });

  router.patch("/vaccines/:code", requireAuth, async (req, res, next) => {
    try {
      const child = await assertChildOwner(req.params.id, req.user._id);
      await ensureVaccineRecords(child);
      const record = await VaccineRecord.findOne({
        childId: child._id,
        vaccineCode: req.params.code,
      });
      if (!record) throw new AppError(404, "NOT_FOUND", "Vaccine not found");
      const status = req.body?.status || "completed";
      if (!["upcoming", "completed", "skipped"].includes(status)) {
        throw new AppError(400, "VALIDATION", "Invalid status");
      }
      record.status = status;
      record.completedAt = status === "completed" ? new Date() : null;
      if (req.body?.notes) record.notes = String(req.body.notes);
      await record.save();
      res.json({ vaccine: serializeVaccine(record) });
    } catch (err) {
      next(err);
    }
  });

  return router;
}
