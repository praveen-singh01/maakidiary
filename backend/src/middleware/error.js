export class AppError extends Error {
  constructor(status, code, message) {
    super(message);
    this.status = status;
    this.code = code;
  }
}

export function errorHandler(err, _req, res, _next) {
  const status = err.status || 500;
  const code = err.code || (status === 500 ? "INTERNAL" : "ERROR");
  const message =
    status === 500 && process.env.NODE_ENV === "production"
      ? "Something went wrong"
      : err.message || "Error";

  if (status >= 500) {
    console.error(err);
  }

  res.status(status).json({ error: { code, message } });
}

export function notFoundHandler(_req, res) {
  res.status(404).json({ error: { code: "NOT_FOUND", message: "Route not found" } });
}
