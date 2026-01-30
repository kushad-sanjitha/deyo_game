import mongoose from "mongoose";

const UserSchema = new mongoose.Schema(
  {
    name: { type: String, required: true },
    email: { type: String, required: true, unique: true },
    password: { type: String, required: true },
    roles: {
      type: [String],
      enum: ["admin", "player"],
      default: ["player"],
    },
    profilePicture: {type: String, default: null},
    fluttermoji: {type: String, default: null},
    currentLevel: { type: mongoose.Schema.Types.ObjectId, ref: "GameLevel", default: null },
    currentScore: { type: Number, default: 0 },
    totalScore: { type: Number, default: 0 },
    currentRound: { type: Number, default: 1 },
    isLevelCompleted: { type: Boolean, default: false },
    isGameCompleted: { type: Boolean, default: false },
  },
  { timestamps: true } 
);

export default mongoose.model("User", UserSchema);
