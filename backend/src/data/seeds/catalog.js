import { Activity } from "../../modules/activities/activity.model.js";
import { NutritionPlan } from "../../modules/nutrition/nutrition.model.js";
import { VaccineSchedule } from "../../modules/vaccines/vaccine.model.js";
import { Milestone } from "../../modules/milestones/milestone.model.js";
import { ContentItem } from "../../modules/content/content.model.js";

export async function seedCatalogs() {
  const activityCount = await Activity.countDocuments();
  if (activityCount === 0) {
    await Activity.insertMany([
      {
        slug: "face-voice-game",
        title: "Face & Voice Game",
        category: "brain",
        ageMinMonths: 0,
        ageMaxMonths: 6,
        durationMins: 5,
        steps: [
          "Hold baby close to your face",
          "Slowly move left and right while talking",
          "Try eye contact, different sounds, and smiles",
        ],
        whyItMatters:
          "Responsive interaction and early learning support healthy cognitive and social development.",
      },
      {
        slug: "tummy-time",
        title: "Tummy Time",
        category: "play",
        ageMinMonths: 0,
        ageMaxMonths: 8,
        durationMins: 5,
        steps: [
          "Place baby on a firm, safe surface on their tummy",
          "Get face-to-face and talk or sing",
          "Start with 1–2 minutes; build up gradually",
        ],
        whyItMatters: "Builds neck, shoulder, and core strength for later motor milestones.",
      },
      {
        slug: "feeding-check",
        title: "Feeding guidance",
        category: "feeding",
        ageMinMonths: 0,
        ageMaxMonths: 60,
        durationMins: 10,
        steps: ["Follow hunger cues", "Burp after feeds", "Note wet diapers and comfort"],
        whyItMatters: "Responsive feeding supports growth and bonding.",
      },
      {
        slug: "bedtime-wind-down",
        title: "Bedtime wind-down",
        category: "sleep",
        ageMinMonths: 0,
        ageMaxMonths: 60,
        durationMins: 15,
        steps: ["Dim lights", "Soft song or story", "Consistent put-down routine"],
        whyItMatters: "Predictable routines help babies settle and learn day-night patterns.",
      },
      {
        slug: "health-glance",
        title: "Health check-in",
        category: "health",
        ageMinMonths: 0,
        ageMaxMonths: 60,
        durationMins: 2,
        steps: ["Review upcoming vaccines", "Note any fever or unusual symptoms", "Hydration & diapers OK?"],
        whyItMatters: "Small daily awareness catches issues early — see a doctor if worried.",
      },
      {
        slug: "skin-to-skin",
        title: "Bonding cuddle",
        category: "bonding",
        ageMinMonths: 0,
        ageMaxMonths: 24,
        durationMins: 5,
        steps: ["Hold baby close", "Soft eye contact", "Gentle talk or hum"],
        whyItMatters: "Warm, responsive caregiving builds secure attachment.",
      },
      {
        slug: "object-permanence-play",
        title: "Peek-a-boo discovery",
        category: "brain",
        ageMinMonths: 6,
        ageMaxMonths: 18,
        durationMins: 5,
        steps: ["Hide a toy under a cloth", "Ask where it went", "Reveal with joy"],
        whyItMatters: "Supports object permanence and joyful attention skills.",
        premium: true,
      },
    ]);
  }

  if ((await NutritionPlan.countDocuments()) === 0) {
    await NutritionPlan.insertMany([
      {
        ageBand: "0-6 Months",
        ageMinMonths: 0,
        ageMaxMonths: 5,
        cuisineRegion: "north_indian",
        vegetarian: true,
        meals: [
          {
            slot: "breakfast",
            title: "Breastmilk / Formula",
            foods: ["Breastmilk or infant formula as advised"],
            nutrients: ["Hydration", "Protein", "Fats"],
          },
        ],
        tips: ["Exclusive milk feeds until complementary foods around 6 months (WHO)."],
        nutrientFocus: ["Iron stores", "Healthy fats"],
      },
      {
        ageBand: "6-8 Months",
        ageMinMonths: 6,
        ageMaxMonths: 8,
        cuisineRegion: "north_indian",
        vegetarian: true,
        meals: [
          {
            slot: "breakfast",
            title: "Ragi porridge",
            foods: ["Soft ragi porridge", "Optional breastmilk thinned"],
            nutrients: ["Iron", "Calcium"],
          },
          {
            slot: "lunch",
            title: "Dal + rice (mashed)",
            foods: ["Moong dal", "Soft rice mashed"],
            nutrients: ["Protein", "Iron"],
          },
          {
            slot: "snack",
            title: "Banana",
            foods: ["Ripe banana mashed"],
            nutrients: ["Potassium", "Energy"],
          },
          {
            slot: "dinner",
            title: "Khichdi soft",
            foods: ["Soft vegetable khichdi"],
            nutrients: ["Protein", "Fiber"],
          },
        ],
        tips: [
          "Introduce one new food at a time",
          "Keep textures soft and appropriately mashed",
          "Breastmilk/formula remains important",
        ],
        nutrientFocus: ["Iron", "Protein", "Healthy fats"],
      },
      {
        ageBand: "6-8 Months",
        ageMinMonths: 6,
        ageMaxMonths: 8,
        cuisineRegion: "south_indian",
        vegetarian: true,
        meals: [
          {
            slot: "breakfast",
            title: "Soft ragi / rice porridge",
            foods: ["Ragi porridge", "Soft idli mashed with dal"],
            nutrients: ["Iron", "Protein"],
          },
          {
            slot: "lunch",
            title: "Dal rice mashed",
            foods: ["Toor/moong dal", "Rice"],
            nutrients: ["Protein"],
          },
          {
            slot: "snack",
            title: "Steamed fruit",
            foods: ["Steamed apple or banana"],
            nutrients: ["Fiber"],
          },
          {
            slot: "dinner",
            title: "Soft khichdi",
            foods: ["Rice + dal khichdi"],
            nutrients: ["Protein"],
          },
        ],
        tips: ["Avoid honey under 1 year", "No added salt/sugar initially"],
        nutrientFocus: ["Iron", "Protein"],
      },
    ]);
  }

  if ((await VaccineSchedule.countDocuments()) === 0) {
    await VaccineSchedule.create({
      version: "iap-illustrative-2024",
      source: "IAP-inspired illustrative — confirm with pediatrician",
      items: [
        { code: "BCG", name: "BCG", dueAgeDays: 0, dose: "1" },
        { code: "OPV0", name: "OPV-0", dueAgeDays: 0, dose: "0" },
        { code: "HEPB0", name: "Hepatitis B (birth)", dueAgeDays: 0, dose: "1" },
        { code: "DPT1", name: "DTwP / DTaP-1", dueAgeDays: 42, dose: "1" },
        { code: "IPV1", name: "IPV-1", dueAgeDays: 42, dose: "1" },
        { code: "HIB1", name: "Hib-1", dueAgeDays: 42, dose: "1" },
        { code: "ROTA1", name: "Rotavirus-1", dueAgeDays: 42, dose: "1" },
        { code: "PCV1", name: "PCV-1", dueAgeDays: 42, dose: "1" },
        { code: "DPT2", name: "DTwP / DTaP-2", dueAgeDays: 70, dose: "2" },
        { code: "PCV2", name: "PCV-2", dueAgeDays: 70, dose: "2" },
        { code: "DPT3", name: "DTwP / DTaP-3", dueAgeDays: 98, dose: "3" },
        { code: "PCV3", name: "PCV-3", dueAgeDays: 98, dose: "3" },
        { code: "MMR1", name: "MMR-1", dueAgeDays: 270, dose: "1" },
      ],
    });
  }

  if ((await Milestone.countDocuments()) === 0) {
    await Milestone.insertMany([
      {
        code: "smile-people",
        title: "Smiles at people",
        area: "social",
        ageMinWeeks: 4,
        ageMaxWeeks: 12,
        description: "Social smile in response to faces",
      },
      {
        code: "cooing",
        title: "Makes cooing sounds",
        area: "language",
        ageMinWeeks: 6,
        ageMaxWeeks: 16,
        description: "Early vocal play",
      },
      {
        code: "head-control",
        title: "Improving head control",
        area: "motor",
        ageMinWeeks: 8,
        ageMaxWeeks: 20,
        description: "Holds head more steadily during tummy time",
      },
      {
        code: "tracks-face",
        title: "Follows faces with eyes",
        area: "cognitive",
        ageMinWeeks: 4,
        ageMaxWeeks: 16,
        description: "Tracks caregivers side to side",
      },
      {
        code: "reaches-toys",
        title: "Reaches for toys",
        area: "motor",
        ageMinWeeks: 16,
        ageMaxWeeks: 28,
        description: "Intentional reach and grasp emerging",
      },
    ]);
  }

  if ((await ContentItem.countDocuments()) === 0) {
    await ContentItem.insertMany([
      {
        type: "video",
        title: "Tummy time basics",
        category: "Activities",
        summary: "Safe, short tummy sessions for newborns",
        thumbnailUrl: "",
      },
      {
        type: "article",
        title: "Complementary feeding at 6 months",
        category: "Nutrition",
        summary: "Indian first foods — soft, iron-rich starts",
      },
      {
        type: "article",
        title: "Safe sleep checklist",
        category: "Sleep",
        summary: "Simple bedtime routine ideas",
      },
      {
        type: "course",
        title: "First 1000 days overview",
        category: "Development",
        summary: "Nutrition, care, and early learning — expert-led",
        premium: true,
      },
      {
        type: "course",
        title: "Vaccines explained for parents",
        category: "Health",
        summary: "What each shot is for — talk to your doctor too",
      },
    ]);
  }
}
