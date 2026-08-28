import { Router } from "express";
import { serializeUser } from "../auth/auth.routes.js";
import { User } from "../auth/user.model.js";

export function createSubscriptionRouter({ requireAuth, env }) {
  const router = Router();

  router.get("/entitlement", requireAuth, async (req, res, next) => {
    try {
      const user = await User.findById(req.user._id);
      res.json({ entitlement: serializeUser(user, env) });
    } catch (err) {
      next(err);
    }
  });

  router.post("/subscriptions/razorpay/monthly", requireAuth, async (req, res, next) => {
    try {
      // Stub checkout — real Razorpay keys enable live flow later
      if (!env.RAZORPAY_KEY_ID) {
        const until = new Date();
        until.setDate(until.getDate() + 30);
        await User.updateOne({ _id: req.user._id }, { premiumUntil: until });
        return res.json({
          mode: "stub",
          message: "Local stub: premium granted for 30 days",
          premiumUntil: until.toISOString(),
        });
      }
      res.json({
        mode: "razorpay",
        plan: "monthly",
        amountInr: 199,
        keyId: env.RAZORPAY_KEY_ID,
        message: "Configure client checkout with returned key",
      });
    } catch (err) {
      next(err);
    }
  });

  router.post("/subscriptions/razorpay/yearly", requireAuth, async (req, res, next) => {
    try {
      if (!env.RAZORPAY_KEY_ID) {
        const until = new Date();
        until.setFullYear(until.getFullYear() + 1);
        await User.updateOne({ _id: req.user._id }, { premiumUntil: until });
        return res.json({
          mode: "stub",
          message: "Local stub: premium granted for 1 year",
          premiumUntil: until.toISOString(),
        });
      }
      res.json({
        mode: "razorpay",
        plan: "yearly",
        amountInr: 999,
        keyId: env.RAZORPAY_KEY_ID,
      });
    } catch (err) {
      next(err);
    }
  });

  return router;
}
