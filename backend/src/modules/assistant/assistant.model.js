import mongoose from "mongoose";

const messageSchema = new mongoose.Schema(
  {
    role: { type: String, enum: ["user", "assistant"], required: true },
    content: { type: String, required: true },
    disclaimer: { type: String, default: "" },
  },
  { timestamps: true }
);

const threadSchema = new mongoose.Schema(
  {
    userId: { type: mongoose.Schema.Types.ObjectId, ref: "User", required: true, index: true },
    childId: { type: mongoose.Schema.Types.ObjectId, ref: "Child", required: true, index: true },
    messages: { type: [messageSchema], default: [] },
  },
  { timestamps: true }
);

export const ChatThread =
  mongoose.models.ChatThread || mongoose.model("ChatThread", threadSchema);

const DISCLAIMER =
  "General guidance only — not medical advice. Contact your pediatrician for urgent or concerning symptoms.";

const KB = [
  {
    keys: ["breakfast", "nashta", "7 month", "7-month", "saat mahine"],
    answer:
      "For a ~7-month-old starting complementary foods, soft options can include:\n• Ragi / suji soft porridge\n• Mashed banana or steamed apple puree\n• Soft dal + rice mashed well\nStart with 1–2 spoons, watch for allergies, and keep breastmilk/formula as the main nutrition source.",
  },
  {
    keys: ["neend", "sleep", "raat", "night waking"],
    answer:
      "Night waking is common in infants. Check feeding needs, a calm bedtime routine, and a safe sleep space. If breathing issues, fever, or unusual lethargy appear, contact a pediatrician promptly.",
  },
  {
    keys: ["tummy time", "tummy"],
    answer:
      "Short, supervised tummy sessions a few times a day build neck and core strength. Start with 1–2 minutes on a firm surface while you stay face-to-face. Stop if baby is distressed and try again later.",
  },
  {
    keys: ["feed", "feeding", "breast"],
    answer:
      "Feeding frequency varies by age. Responsive feeding (watching hunger/fullness cues) matters more than a rigid count. Sudden refusal with fever, dehydration signs, or weight concerns needs a pediatric visit.",
  },
];

export function curatedReply(question) {
  const q = question.toLowerCase();
  for (const entry of KB) {
    if (entry.keys.some((k) => q.includes(k))) {
      return entry.answer;
    }
  }
  return (
    "I can help with general guidance on feeding, sleep, play, and age-appropriate activities from our curated parenting base.\n\n" +
    "Please share your baby's age and the specific concern. For fever, breathing difficulty, seizures, or sudden unusual behavior, contact a pediatrician or emergency care now."
  );
}

export { DISCLAIMER };
