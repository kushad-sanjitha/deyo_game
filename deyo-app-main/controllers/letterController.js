import LettersSounds from "../models/LettersSounds.js";
import GameLevel from "../models/GameLevel.js";

/**
 * @desc Create a new letter
 * @route POST /api/v1/letter
 * @access Private (Admin only)
 */
const addLetter = async (req, res) => {
  try {
    const { letter } = req.body;
    console.log("req.body", req.body);
    console.log("req.file", req.file);

    // Validate request body
    if (!letter) {
      return res.status(400).json({ message: "Letter is required." });
    }

    const newLetter = new LettersSounds({
      letter,
      audioUrl: req.file
        ? `${req.protocol}://${req.get("host")}/uploads/sounds/${
            req.file.filename
          }`
        : undefined,
    });
    await newLetter.save();

    res
      .status(201)
      .json({ message: "Letter created successfully", data: newLetter });
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: "Server error" });
  }
};

/**
 * @desc Fetch letters, sound, and correct letter for a round
 * @route GET /api/v1/letter/level/:levelId/round/:roundNumber
 * @access Private (Admin only)
 */
const getRandomLetters = async (req, res) => {
  try {
    const { levelId, roundNumber } = req.params;

    // Fetch level data (rounds, grid size, etc.)
    const level = await GameLevel.findOne({ _id: levelId });
    if (!level) return res.status(404).json({ message: "Level not found" });

    // Validate round number
    if (roundNumber < 1 || roundNumber > level.config.totalRounds) {
      return res.status(400).json({ message: "Invalid round number." });
    }

    // Fetch random letters using $sample
    const letterGrid = await LettersSounds.aggregate([
      { $sample: { size: level.config.gridSize } }, // Fetch random letters
    ]);

    if (!letterGrid.length) {
      return res.status(404).json({ message: "No letters available." });
    }

    // Randomly choose the correct letter from the grid
    const correctLetter =
      letterGrid[Math.floor(Math.random() * letterGrid.length)];

    res.status(200).json({
      data: {
        round: parseInt(roundNumber),
        letters: letterGrid.map((l) => l.letter), // Only send letters
        sound: correctLetter.letter,
        audioUrl: correctLetter.audioUrl,
      },
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: "Server error" });
  }
};

/**
 * @desc Delete a letter
 * @route DELETE /api/v1/letters/:letterId
 * @access Private (Admin only)
 */
const deleteLetter = async (req, res) => {
  try {
    const { letterId } = req.params;

    const deletedLetter = await LettersSounds.findByIdAndDelete(letterId);
    if (!deletedLetter) {
      return res.status(404).json({ message: "Letter not found" });
    }

    res.status(200).json({ message: "Letter deleted successfully" });
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: "Server error" });
  }
};

/**
 * @desc Fetch all letters
 * @route GET /api/v1/letters
 * @access Private
 */
const getAllLetters = async (req, res) => {
  try {
    const letters = await LettersSounds.find().sort({ letter: 1 });

    if (!letters || letters.length === 0) {
      return res.status(404).json({ message: "No letters found" });
    }

    res.status(200).json({ data: letters });
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: "Server error" });
  }
};

export default {
  addLetter,
  getRandomLetters,
  deleteLetter,
  getAllLetters,
};
