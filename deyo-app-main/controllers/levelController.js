import mongoose from "mongoose";
import GameLevel from "../models/GameLevel.js";
import Game from "../models/Game.js";

/**
 * @desc Create a new level for a game
 * @route POST /api/v1/levels
 * @access Private (Admin only)
 */
const createLevel = async (req, res) => {
  try {
    const { gameId, level, totalRounds, gridSize, timeLimit, score, backgroundImage } = req.body;

    // Validate gameId
    if (!mongoose.Types.ObjectId.isValid(gameId)) {
      return res.status(400).json({ message: "Invalid game ID" });
    }

    // Check if the level already exists
    const existingLevel = await GameLevel.findOne({ level });
    if (existingLevel) {
      return res
        .status(400)
        .json({ message: "Level already exists for this game." });
    }

    // Check if the game exists
    const game = await Game.findById(gameId);
    if (!game) return res.status(404).json({ message: "Game not found" });

    // Create the new level
    const newLevel = new GameLevel({
      game: gameId,
      level,
      config: {
        totalRounds,
        gridSize,
        timeLimit,
        score,
        backgroundImage: backgroundImage || (req.file ? `${req.protocol}://${req.get("host")}/uploads/levelImages/${req.file.filename}` : undefined),
      },
    });

    await newLevel.save();

    // Optionally: Add the level to the game's level array
    game.levels.push(newLevel._id);
    await game.save();

    res
      .status(201)
      .json({ message: "Level created successfully", data: newLevel });
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: "Server error" });
  }
};

/**
 * @desc Get all levels for a specific game
 * @route GET /api/v1/levels/game/:gameId
 * @access Private (Admin only)
 */
const getLevelsByGame = async (req, res) => {
  try {
    const { gameId } = req.params;

    if (!mongoose.Types.ObjectId.isValid(gameId)) {
      return res.status(400).json({ message: "Invalid game ID" });
    }

    const levels = await GameLevel.find({ game: gameId }).sort({ level: 1 });
    res.status(200).json({ data: levels });
  } catch (error) {
    console.error("Error fetching levels:", error);
    res.status(500).json({ message: "Server error" });
  }
};

/**
 * @desc Get a single level by ID
 * @route GET /api/v1/levels/level/:levelId
 * @access Private (Admin only)
 */
const getLevelById = async (req, res) => {
  try {
    const { levelId } = req.params;

    if (!mongoose.Types.ObjectId.isValid(levelId)) {
      return res.status(400).json({ message: "Invalid level ID" });
    }

    const level = await GameLevel.findById(levelId);
    if (!level) return res.status(404).json({ message: "Level not found" });

    res.status(200).json({ data: level });
  } catch (error) {
    console.error("Error fetching level:", error);
    res.status(500).json({ message: "Server error" });
  }
};

/**
 * @desc Update a level
 * @route PATCH /api/v1/levels/:levelId
 * @access Private (Admin only)
 */
const updateLevel = async (req, res) => {
  try {
    const { levelId } = req.params;

    if (!mongoose.Types.ObjectId.isValid(levelId)) {
      return res.status(400).json({ message: "Invalid level ID" });
    }

    const level = await GameLevel.findById(levelId);
    if (!level) {
      return res.status(404).json({ message: "Level not found" });
    }

    // if (req.file) {
    //   try {
    //     const uploadedUrl = await uploadToGCS(req.file);
    //     req.validatedConfig.backgroundImage = uploadedUrl;
    //   } catch (err) {
    //     console.error("Image upload failed:", err);
    //     return res
    //       .status(500)
    //       .json({ message: "Image upload failed", error: err.message });
    //   }
    // }

    // ✅ Construct image URL if a file was uploaded
    if (req.file) {
      const imageUrl = `${req.protocol}://${req.get("host")}/uploads/levelImages/${req.file.filename}`;
      req.validatedConfig.backgroundImage = imageUrl;
    }

    // Merge existing config with updated fields
    level.config = {
      ...level.config,
      ...req.validatedConfig,
    };

    await level.save();

    res.status(200).json({
      message: "Level updated successfully",
      data: level,
    });
  } catch (error) {
    console.error("Error updating level:", error);
    res.status(500).json({ message: "Server error" });
  }
};

/**
 * @desc Delete a level
 * @route DELETE /api/v1/levels/:levelId
 * @access Private (Admin only)
 */
export const deleteLevel = async (req, res) => {
  try {
    const { levelId } = req.params;

    if (!mongoose.Types.ObjectId.isValid(levelId)) {
      return res.status(400).json({ message: "Invalid level ID" });
    }

    const deletedLevel = await GameLevel.findByIdAndDelete(levelId);
    if (!deletedLevel)
      return res.status(404).json({ message: "Level not found" });

    // Remove the level reference from the game
    await Game.updateMany({}, { $pull: { levels: levelId } });

    res.status(200).json({ message: "Level deleted successfully" });
  } catch (error) {
    console.error("Error deleting level:", error);
    res.status(500).json({ message: "Server error" });
  }
};

export default {
  getLevelsByGame,
  createLevel,
  getLevelById,
  updateLevel,
  deleteLevel,
};
