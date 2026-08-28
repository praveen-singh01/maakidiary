import { Router } from "express";
import { assertChildOwner } from "../../middleware/auth.js";
import { AppError } from "../../middleware/error.js";
import { ageInMonths } from "../children/child.model.js";
import { NutritionPlan, serializeNutrition } from "./nutrition.model.js";

export function createNutritionRouter({ requireAuth, requirePremium }) {
  const router = Router({ mergeParams: true });

  router.get("/nutrition", requireAuth, requirePremium, async (req, res, next) => {
    try {
      const child = await assertChildOwner(req.params.id, req.user._id);
      const months = ageInMonths(child.dob);
      const cuisine = child.diet?.cuisineRegion || "north_indian";
      const vegetarian = child.diet?.vegetarian !== false;

      let plan = await NutritionPlan.findOne({
        ageMinMonths: { $lte: months },
        ageMaxMonths: { $gte: months },
        cuisineRegion: cuisine,
        vegetarian,
      });
      if (!plan) {
        plan = await NutritionPlan.findOne({
          ageMinMonths: { $lte: months },
          ageMaxMonths: { $gte: months },
        });
      }
      if (!plan) {
        throw new AppError(404, "NOT_FOUND", "No nutrition plan for this age yet");
      }

      const allergies = new Set((child.diet?.allergies || []).map((a) => a.toLowerCase()));
      const filtered = {
        ...serializeNutrition(plan),
        meals: plan.meals.map((m) => ({
          slot: m.slot,
          title: m.title,
          foods: m.foods.filter((f) => ![...allergies].some((a) => f.toLowerCase().includes(a))),
          nutrients: m.nutrients,
        })),
        eggAllowed: child.diet?.eggAllowed === true,
        message:
          months < 6
            ? "Exclusive breastfeeding / formula guidance applies before complementary feeding (~6 months)."
            : "Indian complementary feeding guidance — confirm texture & portions with your pediatrician.",
      };
      res.json({ plan: filtered });
    } catch (err) {
      next(err);
    }
  });

  return router;
}
