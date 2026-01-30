import jwt from "jsonwebtoken";
import admin from "../config/firebase.js"; // Assuming you have Firebase Admin SDK initialized
import User from "../models/User.js"; // Assuming you have a User model defined
/**
 * Middleware to authenticate user using JWT
 * @param {Object} req - Express request object
 * @param {Object} res - Express response object
 * @param {Function} next - Express next middleware function
 */
const authenticate = async (req, res, next) => {
  const authHeader = req.header("Authorization");
  const authType = req.header("X-Auth-Type");

  if (!authHeader || !authHeader.startsWith("Bearer ")) {
    return res
      .status(401)
      .json({ message: "Access denied. No token provided." });
  }

  const token = authHeader.split(" ")[1]; // Extract token after "Bearer"

  if (authType === "jwt") {
    try {
      const decoded = jwt.verify(token, process.env.ACCESS_TOKEN_SECRET);
      req.user = decoded.user;
      return next();
    } catch (e) {
      return res.status(401).json({ message: "Invalid or expired JWT." });
    }
  } else {
    // Default to Firebase
    console.log('token', token)
    try {
      const firebaseUser = await admin.auth().verifyIdToken(token);

      let user = await User.findOne({ email: firebaseUser.email });

      if (!user) {
        return res.status(401).json({ message: "User not found" });
      }

      req.user = user;

      return next();
    } catch (e) {
      return res.status(401).json({ message: "Invalid Firebase token." });
    }
  }
};

export default authenticate;
