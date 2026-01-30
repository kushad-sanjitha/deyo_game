import mongoose from "mongoose";

const GameSchema = new mongoose.Schema(
  {
    name: { type: String, required: true, unique: true }, // Game name
    description: { type: String }, // Optional description about the game
    icon: { type: String }, // Game icon URL
    banner: { type: String }, // Game banner or cover image
    status: { type: String, enum: ["active", "inactive"], default: "active" },
    levels: [{ type: mongoose.Schema.Types.ObjectId, ref: "GameLevel" }], // Reference to levels
  },
  { timestamps: true }
);

export default mongoose.model("Game", GameSchema);
