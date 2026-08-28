import mongoose from "mongoose";

const mealSchema = new mongoose.Schema(
  {
    slot: { type: String, enum: ["breakfast", "lunch", "snack", "dinner"], required: true },
    title: { type: String, required: true },
    foods: { type: [String], default: [] },
    nutrients: { type: [String], default: [] },
  },
  { _id: false }
);

const nutritionSchema = new mongoose.Schema(
  {
    ageBand: { type: String, required: true },
    ageMinMonths: { type: Number, required: true },
    ageMaxMonths: { type: Number, required: true },
    cuisineRegion: { type: String, default: "north_indian" },
    vegetarian: { type: Boolean, default: true },
    meals: { type: [mealSchema], default: [] },
    tips: { type: [String], default: [] },
    nutrientFocus: { type: [String], default: [] },
  },
  { timestamps: true }
);

export const NutritionPlan =
  mongoose.models.NutritionPlan || mongoose.model("NutritionPlan", nutritionSchema);

export function serializeNutrition(plan) {
  return {
    id: String(plan._id),
    ageBand: plan.ageBand,
    meals: plan.meals,
    tips: plan.tips,
    nutrientFocus: plan.nutrientFocus,
    cuisineRegion: plan.cuisineRegion,
    vegetarian: plan.vegetarian,
  };
}
