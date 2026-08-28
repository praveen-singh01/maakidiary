import { Router } from "express";
import { z } from "zod";
import { AppError } from "../../middleware/error.js";
import { assertChildOwner } from "../../middleware/auth.js";
import { Child, serializeChild } from "./child.model.js";

const createSchema = z.object({
  name: z.string().min(1).max(80),
  dob: z.string().regex(/^\d{4}-\d{2}-\d{2}$/),
  gender: z.enum(["male", "female", "other"]),
  birthWeightKg: z.number().min(0.5).max(8),
  deliveryType: z.enum(["normal", "c_section", "other"]).optional(),
  location: z.string().max(120).optional(),
  diet: z
    .object({
      vegetarian: z.boolean().optional(),
      eggAllowed: z.boolean().optional(),
      allergies: z.array(z.string()).optional(),
      cuisineRegion: z
        .enum(["north_indian", "south_indian", "gujarati", "bengali", "other"])
        .optional(),
    })
    .optional(),
});

export function createChildrenRouter({ requireAuth }) {
  const router = Router();

  router.post("/", requireAuth, async (req, res, next) => {
    try {
      const body = createSchema.parse(req.body);
      const child = await Child.create({
        userId: req.user._id,
        name: body.name,
        dob: new Date(body.dob),
        gender: body.gender,
        birthWeightKg: body.birthWeightKg,
        deliveryType: body.deliveryType || "normal",
        location: body.location || "India",
        diet: body.diet || {},
      });
      res.status(201).json({ child: serializeChild(child) });
    } catch (err) {
      if (err.name === "ZodError") {
        return next(new AppError(400, "VALIDATION", err.issues.map((e) => e.message).join("; ")));
      }
      next(err);
    }
  });

  router.get("/", requireAuth, async (req, res, next) => {
    try {
      const children = await Child.find({ userId: req.user._id }).sort({ createdAt: 1 });
      res.json({ children: children.map(serializeChild) });
    } catch (err) {
      next(err);
    }
  });

  router.get("/:id", requireAuth, async (req, res, next) => {
    try {
      const child = await assertChildOwner(req.params.id, req.user._id);
      res.json({ child: serializeChild(child) });
    } catch (err) {
      next(err);
    }
  });

  router.patch("/:id", requireAuth, async (req, res, next) => {
    try {
      const child = await assertChildOwner(req.params.id, req.user._id);
      const body = createSchema.partial().parse(req.body);
      if (body.name !== undefined) child.name = body.name;
      if (body.dob !== undefined) child.dob = new Date(body.dob);
      if (body.gender !== undefined) child.gender = body.gender;
      if (body.birthWeightKg !== undefined) child.birthWeightKg = body.birthWeightKg;
      if (body.deliveryType !== undefined) child.deliveryType = body.deliveryType;
      if (body.location !== undefined) child.location = body.location;
      if (body.diet !== undefined) child.diet = { ...child.diet.toObject?.() ?? child.diet, ...body.diet };
      await child.save();
      res.json({ child: serializeChild(child) });
    } catch (err) {
      if (err.name === "ZodError") {
        return next(new AppError(400, "VALIDATION", err.issues.map((e) => e.message).join("; ")));
      }
      next(err);
    }
  });

  return router;
}
