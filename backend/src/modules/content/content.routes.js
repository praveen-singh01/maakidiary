import { Router } from "express";
import { ContentItem, serializeContent } from "./content.model.js";

export function createContentRouter({ requireAuth }) {
  const router = Router();

  router.get("/", requireAuth, async (req, res, next) => {
    try {
      const q = (req.query.q || "").toString().trim();
      const category = (req.query.category || "").toString().trim();
      const filter = {};
      if (category) filter.category = category;
      if (q) filter.$text = { $search: q };
      const items = await ContentItem.find(filter).sort({ createdAt: -1 }).limit(50);
      const categories = await ContentItem.distinct("category");
      res.json({
        categories,
        recommended: items.filter((i) => i.type === "video" || i.type === "article").slice(0, 6).map(serializeContent),
        courses: items.filter((i) => i.type === "course").map(serializeContent),
        items: items.map(serializeContent),
      });
    } catch (err) {
      next(err);
    }
  });

  return router;
}
