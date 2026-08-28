import { Router } from "express";
import { assertChildOwner } from "../../middleware/auth.js";
import { AppError } from "../../middleware/error.js";
import { ChatThread, curatedReply, DISCLAIMER } from "./assistant.model.js";

export function createAssistantRouter({ requireAuth, requirePremium }) {
  const router = Router({ mergeParams: true });

  router.get("/assistant/messages", requireAuth, requirePremium, async (req, res, next) => {
    try {
      const child = await assertChildOwner(req.params.id, req.user._id);
      const thread = await ChatThread.findOne({ userId: req.user._id, childId: child._id });
      res.json({
        messages: (thread?.messages || []).map((m) => ({
          role: m.role,
          content: m.content,
          disclaimer: m.disclaimer || undefined,
          createdAt: m.createdAt,
        })),
      });
    } catch (err) {
      next(err);
    }
  });

  router.post("/assistant/messages", requireAuth, requirePremium, async (req, res, next) => {
    try {
      const child = await assertChildOwner(req.params.id, req.user._id);
      const content = String(req.body?.content || "").trim();
      if (!content || content.length > 2000) {
        throw new AppError(400, "VALIDATION", "content required (max 2000 chars)");
      }
      let thread = await ChatThread.findOne({ userId: req.user._id, childId: child._id });
      if (!thread) {
        thread = await ChatThread.create({
          userId: req.user._id,
          childId: child._id,
          messages: [],
        });
      }
      thread.messages.push({ role: "user", content });
      const answer = curatedReply(content);
      thread.messages.push({ role: "assistant", content: answer, disclaimer: DISCLAIMER });
      await thread.save();
      const assistantMsg = thread.messages[thread.messages.length - 1];
      res.status(201).json({
        message: {
          role: "assistant",
          content: assistantMsg.content,
          disclaimer: DISCLAIMER,
        },
      });
    } catch (err) {
      next(err);
    }
  });

  return router;
}
