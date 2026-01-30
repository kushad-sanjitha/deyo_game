import express from "express";
import authenticate from "../../middlewares/authMiddleware.js";
import allowRoles from "../../middlewares/authorize.js";
import uploadMiddleware from "../../middlewares/uploadMiddleware.js";
import levelController from "../../controllers/levelController.js";
import validateLevelUpdate from "../../middlewares/validateLevelUpdate.js";
import createUploader from "../../utils/uploads.js";
const router = express.Router();

const upload = createUploader("levelImages");

// Get a single level by ID
router.get("/:levelId", authenticate, levelController.getLevelById);

// Create a new level
router.post("/", authenticate, allowRoles("admin"), upload.single("backgroundImage"), levelController.createLevel);

// Update an existing level
// router.patch("/:levelId", authenticate, allowRoles("admin"), upload.single("backgroundImage"), validateLevelUpdate, updateLevel);
router.patch("/:levelId", authenticate, allowRoles("admin"), upload.single("backgroundImage"), validateLevelUpdate, levelController.updateLevel);

// Delete a level
router.delete("/:levelId", authenticate, allowRoles("admin"), levelController.deleteLevel);



export default router;