/**
 * Fake verifier for local/dev: token "dev" or "fake:<uid>" or any non-empty string maps to a stable uid.
 */
export function createFakeIdentityVerifier() {
  return {
    async verifyIdToken(token) {
      if (!token) throw new Error("Empty token");
      if (token === "admin") {
        return { uid: "admin-uid", email: "admin@nurturenest.local", name: "Admin" };
      }
      if (token.startsWith("fake:")) {
        const uid = token.slice(5) || "dev-user";
        return { uid, email: `${uid}@nurturenest.local`, name: "Dev Parent" };
      }
      return {
        uid: token === "dev" ? "dev-user" : `uid-${Buffer.from(token).toString("hex").slice(0, 16)}`,
        email: "parent@nurturenest.local",
        name: "Priya",
      };
    },
  };
}

/**
 * Production verifier — mirrors Khatushyam-superapp Firebase Admin pattern.
 * Uses Application Default Credentials (GOOGLE_APPLICATION_CREDENTIALS or gcloud ADC).
 */
export function createFirebaseIdentityVerifier(projectId) {
  let ready;
  async function ensure() {
    if (ready) return ready;
    const { applicationDefault, getApps, initializeApp } = await import("firebase-admin/app");
    const { getAuth } = await import("firebase-admin/auth");
    const app =
      getApps()[0] ??
      initializeApp({
        credential: applicationDefault(),
        projectId: projectId || undefined,
      });
    ready = { getAuth: () => getAuth(app) };
    return ready;
  }

  return {
    async verifyIdToken(token) {
      const { getAuth } = await ensure();
      const decoded = await getAuth().verifyIdToken(token);
      return {
        uid: decoded.uid,
        email: decoded.email,
        name: decoded.name,
        picture: decoded.picture,
      };
    },
  };
}
