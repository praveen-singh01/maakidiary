import { Router } from "express";
import { User } from "./user.model.js";

export function createAuthRouter({ requireAuth, env }) {
  const router = Router();

  router.post("/session", requireAuth, async (req, res, next) => {
    try {
      res.json({
        user: serializeUser(req.user, env),
      });
    } catch (err) {
      next(err);
    }
  });

  router.get("/me", requireAuth, async (req, res, next) => {
    try {
      const user = await User.findById(req.user._id);
      res.json({ user: serializeUser(user, env) });
    } catch (err) {
      next(err);
    }
  });

  router.post("/me/fcm-token", requireAuth, async (req, res, next) => {
    try {
      const token = String(req.body?.token || "").trim();
      if (!token) {
        return res.status(400).json({ error: { code: "VALIDATION", message: "token required" } });
      }
      await User.updateOne(
        { _id: req.user._id },
        { $addToSet: { fcmTokens: token } }
      );
      res.json({ ok: true });
    } catch (err) {
      next(err);
    }
  });

  return router;
}

export function serializeUser(user, env) {
  const until = user.premiumUntil ? new Date(user.premiumUntil) : null;
  const premium = Boolean(env?.PREMIUM_BYPASS) || (until && until > new Date());
  return {
    id: String(user._id),
    email: user.email,
    displayName: user.displayName,
    photoUrl: user.photoUrl,
    role: user.role,
    premium,
    premiumUntil: until ? until.toISOString() : null,
  };
}
