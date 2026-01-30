import mongoose from "mongoose";
import Game from "../models/Game.js";

/**
 * @desc Get all games
 * @route GET /api/v1/games
 * @access Private (Admin only)
 */
const getAllGames = async (req, res) => {
  try {
    const games = await Game.find().populate("levels").sort({ createdAt: -1 });
    res.status(200).json({ data: games });
  } catch (error) {
    console.error("Error fetching games:", error);
    res.status(500).json({ message: "Server error" });
  }
};

/**
 * @desc Create a new game
 * @route POST /api/v1/games
 * @access Private (Admin only)
 */
const createGame = async (req, res) => {
  try {
    const { name, description, icon, banner, levelIds } = req.body;

    // Validate levelIds
    if (levelIds && !levelIds.every(id => mongoose.Types.ObjectId.isValid(id))) {
      return res.status(400).json({ message: "Invalid Level ID(s)" });
    }

    const newGame = new Game({
      name,
      description,
      icon,
      banner,
      levels: levelIds || [],
    });

    await newGame.save();

    res.status(201).json({ message: "Game created successfully", data: newGame });
  } catch (error) {
    console.error("Error creating game:", error);
    res.status(500).json({ message: "Server error" });
  }
};

/**
 * @desc Update an existing game
 * @route PATCH /api/v1/games/:gameId
 * @access Private (Admin only)
 */
const updateGame = async (req, res) => {
  try {
    const { gameId } = req.params;
    const updateFields = req.body;

    // Ensure levelIds are valid if provided
    if (updateFields.levels && !updateFields.levels.every(id => mongoose.Types.ObjectId.isValid(id))) {
      return res.status(400).json({ message: "Invalid Level ID(s)" });
    }

    // if (req.file) {
    //   try {
    //     const uploadedUrl = await uploadToGCS(req.file);
    //     updateFields.banner = uploadedUrl;
    //   } catch (err) {
    //     console.error("Image upload failed:", err);
    //     return res
    //       .status(500)
    //       .json({ message: "Image upload failed", error: err.message });
    //   }
    // }

    // ✅ If banner uploaded, construct the full URL
    if (req.file) {
      const bannerUrl = `${req.protocol}://${req.get("host")}/uploads/gameImages/${req.file.filename}`;
      updateFields.banner = bannerUrl;
    }

    // ✅ First update the game
    await Game.findByIdAndUpdate(
      gameId,
      { $set: updateFields, updatedAt: Date.now() },
      { new: true }
    );

    // ✅ Fetch the updated game with populated levels
    const updatedGame = await Game.findById(gameId).populate("levels");

    if (!updatedGame) return res.status(404).json({ message: "Game not found" });

    res.status(200).json({ message: "Game updated successfully", data: updatedGame });
  } catch (error) {
    console.error("Error updating game:", error);
    res.status(500).json({ message: "Server error" });
  }
};

/**
 * @desc Delete a game
 * @route DELETE /api/v1/games/:gameId
 * @access Private (Admin only)
 */
const deleteGame = async (req, res) => {
  try {
    const { gameId } = req.params;
    const deletedGame = await Game.findByIdAndDelete(gameId);

    if (!deletedGame) return res.status(404).json({ message: "Game not found" });

    res.status(200).json({ message: "Game deleted successfully" });
  } catch (error) {
    console.error("Error deleting game:", error);
    res.status(500).json({ message: "Server error" });
  }
};

export default {
  getAllGames,
  createGame,
  updateGame,
  deleteGame,
};