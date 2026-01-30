import express from "express";
import authenticate from "../../middlewares/authMiddleware.js";
import letterController from '../../controllers/letterController.js';
import allowRoles from "../../middlewares/authorize.js";
import createAudioUploader from "../../utils/uploadAudio.js";
const router = express.Router();

const upload = createAudioUploader("sounds");

// Fetch all letters
router.get("/", authenticate, letterController.getAllLetters);

// Add a new letter
router.post("/", authenticate, allowRoles("admin"), upload.single("audioUrl"), letterController.addLetter);

// Fetch letters, sound, and correct letter for a round
router.get("/levels/:levelId/rounds/:roundNumber", authenticate, letterController.getRandomLetters);

// Delete a letter
router.delete("/:letterId", authenticate, allowRoles("admin"), letterController.deleteLetter);

export default router;