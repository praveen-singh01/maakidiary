import { AppError } from "./error.js";
import { User } from "../modules/auth/user.model.js";

/**
 * @param {{ verifyIdToken: (token: string) => Promise<{ uid: string, email?: string, name?: string, picture?: string }> }} identityVerifier
 * @param {{ adminEmails?: string[], premiumBypass?: boolean }} options
 */
export function createAuthMiddleware(identityVerifier, options = {}) {
  return async function requireAuth(req, _res, next) {
    try {
      const header = req.headers.authorization || "";
      const match = header.match(/^Bearer\s+(.+)$/i);
      if (!match) {
        throw new AppError(401, "UNAUTHORIZED", "Missing Bearer token");
      }
      const token = match[1].trim();
      const identity = await identityVerifier.verifyIdToken(token);
      let user = await User.findOne({ firebaseUid: identity.uid });
      if (!user) {
        const email = (identity.email || "").toLowerCase();
        const role = options.adminEmails?.includes(email) ? "admin" : "parent";
        user = await User.create({
          firebaseUid: identity.uid,
          email,
          displayName: identity.name || "Parent",
          photoUrl: identity.picture || "",
          role,
        });
      }
      req.user = user;
      req.identity = identity;
      next();
    } catch (err) {
      if (err instanceof AppError) return next(err);
      next(new AppError(401, "UNAUTHORIZED", err.message || "Invalid token"));
    }
  };
}

export function requirePremium(env) {
  return function premiumGate(req, _res, next) {
    if (env.PREMIUM_BYPASS) return next();
    const until = req.user?.premiumUntil ? new Date(req.user.premiumUntil) : null;
    if (until && until > new Date()) return next();
    next(new AppError(402, "PAYMENT_REQUIRED", "Premium subscription required"));
  };
}

export async function assertChildOwner(childId, userId) {
  const { Child } = await import("../modules/children/child.model.js");
  const child = await Child.findOne({ _id: childId, userId });
  if (!child) {
    throw new AppError(404, "CHILD_NOT_FOUND", "Child not found");
  }
  return child;
}
