import mongoose from "mongoose";

const letterSchema = new mongoose.Schema(
  {
    letter: { type: String, required: true, unique: true, index: true },
    audioUrl: { type: String, required: true },
  },
  { timestamps: true }
);

export default mongoose.model("LettersSounds", letterSchema);
