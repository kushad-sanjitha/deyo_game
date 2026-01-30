import express from 'express';
import authController from '../../controllers/authController.js';
import authenticate from '../../middlewares/authMiddleware.js';
import createUploader from '../../utils/uploads.js';
// import uploadMiddleware from '../../middlewares/uploadMiddleware.js';
const router = express.Router();
// Create an uploader for profile images

const upload = createUploader("profileImages");

// Register route
router.post('/register', authController.register);

// Login route
router.post('/login', authController.login);

// Logout route
router.post('/logout', authenticate, authController.logout);

// forgot password route
router.post('/forgot-password', authController.forgotPassword);

// reset password route
router.post('/reset-password', authController.resetPassword);

// Refresh route
router.get('/refresh-token', authController.refreshToken);

// Get logged-in user profile
router.get("/profile", authenticate, authController.getProfile);

// Update profile
router.put("/profile", authenticate, upload.single("profilePicture"), authController.updateProfile);

// add user
router.post('/add-user', authController.addUser);

export default router;