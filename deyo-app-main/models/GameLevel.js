import mongoose from "mongoose";

const LevelSchema = new mongoose.Schema({
  game: { type: mongoose.Schema.Types.ObjectId, ref: "Game", required: true },
  level: { type: Number, required: true },
  config: {
    totalRounds: { type: Number },
    gridSize: { type: Number },
    timeLimit: { type: Number },
    // relisteningAllowed: { type: Number },
    score: { type: Number },
    backgroundImage: { type: String },
  },
}, { timestamps: true });

export default mongoose.model("GameLevel", LevelSchema);
