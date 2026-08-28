import express from "express";
import cors from "cors";
import helmet from "helmet";
import pinoHttp from "pino-http";
import { errorHandler, notFoundHandler } from "./middleware/error.js";
import { createAuthMiddleware, requirePremium } from "./middleware/auth.js";
import { createAuthRouter } from "./modules/auth/auth.routes.js";
import { createChildrenRouter } from "./modules/children/children.routes.js";
import {
  createDailyPlanRouter,
  createActivitiesRouter,
} from "./modules/dailyPlan/dailyPlan.routes.js";
import { createGrowthRouter } from "./modules/growth/growth.routes.js";
import { createVaccinesRouter } from "./modules/vaccines/vaccine.routes.js";
import { createMilestonesRouter } from "./modules/milestones/milestone.routes.js";
import { createNutritionRouter } from "./modules/nutrition/nutrition.routes.js";
import { createContentRouter } from "./modules/content/content.routes.js";
import { createAssistantRouter } from "./modules/assistant/assistant.routes.js";
import { createSubscriptionRouter } from "./modules/subscriptions/subscription.routes.js";
import { createReportsRouter } from "./modules/reports/reports.routes.js";
import { seedCatalogs } from "./data/seeds/catalog.js";

export function createApp({ env, identityVerifier }) {
  const app = express();
  const requireAuth = createAuthMiddleware(identityVerifier, {
    adminEmails: env.adminEmails,
  });
  const premium = requirePremium(env);

  app.use(helmet());
  app.use(
    cors({
      origin: true,
      credentials: true,
    })
  );
  app.use(express.json({ limit: "1mb" }));
  if (env.NODE_ENV !== "test") {
    app.use(pinoHttp({ autoLogging: env.NODE_ENV === "production" }));
  }

  const mount = (path, router) => {
    app.use(path, router);
  };

  const health = (_req, res) => res.json({ ok: true, service: "maakidiary-api" });
  mount("/v1/health", health);
  mount("/api/v1/health", health);

  const authRouter = createAuthRouter({ requireAuth, env });
  mount("/v1", authRouter);
  mount("/api/v1", authRouter);

  const childrenRouter = createChildrenRouter({ requireAuth });
  // Nested child resources
  childrenRouter.use("/:id", createDailyPlanRouter({ requireAuth }));
  childrenRouter.use("/:id", createGrowthRouter({ requireAuth }));
  childrenRouter.use("/:id", createVaccinesRouter({ requireAuth }));
  childrenRouter.use("/:id", createMilestonesRouter({ requireAuth }));
  childrenRouter.use("/:id", createNutritionRouter({ requireAuth, requirePremium: premium }));
  childrenRouter.use("/:id", createAssistantRouter({ requireAuth, requirePremium: premium }));
  childrenRouter.use("/:id", createReportsRouter({ requireAuth, requirePremium: premium }));

  mount("/v1/children", childrenRouter);
  mount("/api/v1/children", childrenRouter);

  mount("/v1/activities", createActivitiesRouter({ requireAuth }));
  mount("/api/v1/activities", createActivitiesRouter({ requireAuth }));

  mount("/v1/content", createContentRouter({ requireAuth }));
  mount("/api/v1/content", createContentRouter({ requireAuth }));

  const subs = createSubscriptionRouter({ requireAuth, env });
  mount("/v1", subs);
  mount("/api/v1", subs);

  app.post("/v1/admin/seed", requireAuth, async (req, res, next) => {
    try {
      if (req.user.role !== "admin" && env.NODE_ENV === "production") {
        return res.status(403).json({ error: { code: "FORBIDDEN", message: "Admin only" } });
      }
      await seedCatalogs();
      res.json({ ok: true });
    } catch (err) {
      next(err);
    }
  });

  app.use(notFoundHandler);
  app.use(errorHandler);
  return app;
}
