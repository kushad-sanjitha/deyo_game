import express from "express";
import authenticate from "../../middlewares/authMiddleware.js";
import playerController from "../../controllers/playerController.js";

const router = express.Router();


// Fetch all players
router.get("/", authenticate, playerController.getAllPlayers);

export default router;
