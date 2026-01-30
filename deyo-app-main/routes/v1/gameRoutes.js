import express from "express";
import authenticate from "../../middlewares/authMiddleware.js";
import gameController from "../../controllers/gameController.js";
import uploadMiddleware from "../../middlewares/uploadMiddleware.js";
import allowRoles from "../../middlewares/authorize.js";
import levelController from "../../controllers/levelController.js";
import createUploader from "../../utils/uploads.js";
const router = express.Router();

const upload = createUploader("gameImages");

// Fetch all games
router.get("/", authenticate, gameController.getAllGames);

// Create a new game
router.post("/", authenticate, allowRoles("admin"), gameController.createGame);

// Update an existing game
router.patch("/:gameId", authenticate, allowRoles("admin"), upload.single("banner"), gameController.updateGame);

// Get all levels for a specific game
router.get("/:gameId/levels", authenticate, levelController.getLevelsByGame);

// Delete a game
router.delete("/:gameId", authenticate, allowRoles("admin"), gameController.deleteGame);


export default router;