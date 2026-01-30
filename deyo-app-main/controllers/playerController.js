import User from "../models/User.js";

/**
 * @desc Get all players
 * @route GET /api/v1/users
 * @access Public
 */
const getAllPlayers = async (req, res) => {
  try {
    const players = await User.find({ roles: "player" }).select("-password").populate(
      "currentLevel"
    ).sort({ createdAt: -1 });
    
    if (!players || players.length === 0) {
      return res.status(404).json({ message: "No players found" });
    }

    res.status(200).json({
      message: "Players fetched successfully",
      data: players,
    });
  } catch (error) {
    console.error("Error fetching players:", error);
    res.status(500).json({ message: "Server error" });
  }
};

export default {
  getAllPlayers,
};
