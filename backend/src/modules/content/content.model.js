import mongoose from "mongoose";

const contentSchema = new mongoose.Schema(
  {
    type: { type: String, enum: ["article", "course", "video"], required: true },
    title: { type: String, required: true },
    category: { type: String, required: true },
    summary: { type: String, default: "" },
    thumbnailUrl: { type: String, default: "" },
    body: { type: String, default: "" },
    premium: { type: Boolean, default: false },
  },
  { timestamps: true }
);

contentSchema.index({ title: "text", summary: "text", category: "text" });

export const ContentItem =
  mongoose.models.ContentItem || mongoose.model("ContentItem", contentSchema);

export function serializeContent(c) {
  return {
    id: String(c._id),
    type: c.type,
    title: c.title,
    category: c.category,
    summary: c.summary,
    thumbnailUrl: c.thumbnailUrl,
    premium: c.premium,
  };
}
