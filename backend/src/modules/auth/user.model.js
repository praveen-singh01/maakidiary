import mongoose from "mongoose";

const userSchema = new mongoose.Schema(
  {
    firebaseUid: { type: String, required: true, unique: true, index: true },
    email: { type: String, default: "" },
    displayName: { type: String, default: "Parent" },
    photoUrl: { type: String, default: "" },
    role: { type: String, enum: ["parent", "admin"], default: "parent" },
    fcmTokens: { type: [String], default: [] },
    premiumUntil: { type: Date, default: null },
    razorpayCustomerId: { type: String, default: "" },
  },
  { timestamps: true }
);

export const User = mongoose.models.User || mongoose.model("User", userSchema);
