
import bcrypt from "bcryptjs";
import jwt from "jsonwebtoken";
import asyncHandler from "express-async-handler";
import crypto from "crypto";
import User from "../models/User.js";
import GameLevel from "../models/GameLevel.js";
import PasswordResetToken from "../models/PasswordResetToken.js";
import sendTemplatedEmail from "../utils/mailer.js";


/**
 * @desc Register a new user
 * @route POST /api/auth/register
 * @access Public
 */
const register = async (req, res) => {
  const { name, email, password, role } = req.body;

  try {
    // Check if user already exists
    let existingUser = await User.findOne({ email });

     if (existingUser) {
      // If user exists but role is not assigned yet
      if (!existingUser.roles.includes(role)) {
        existingUser.roles.push(role);
        await existingUser.save();
        // return res.status(200).json({
        //   message: `Role '${role}' added to existing user`,
        //   user: { id: existingUser.id, name: existingUser.name, email: existingUser.email, roles: existingUser.roles },
        // });
      }
      return res.status(400).json({ message: "User already exists" });
    }

    // Hash password
    const salt = await bcrypt.genSalt(10);
    const hashedPassword = await bcrypt.hash(password, salt);

    // Create user instance
    const newUser = new User({
      name,
      email,
      password: hashedPassword,
      roles: [role || "player"], // Default to "player" if no role is provided
    });

    await newUser.save();

    // Generate JWT Token
    const token = generateToken(newUser);

    const refreshToken = jwt.sign(
      { email: newUser.email },
      process.env.REFRESH_TOKEN_SECRET,
      { expiresIn: "7d" }
    );

    // Create secure cookie with refresh token
    res.cookie("jwt", refreshToken, {
      httpOnly: true, //accessible only by web server
      secure: true, //https
      sameSite: "Strict", //cross-site cookie
      maxAge: 7 * 24 * 60 * 60 * 1000, //cookie expiry: set to match rT
    });

    return res.status(201).json({
      token,
      user: { id: newUser.id, name: newUser.name, email: newUser.email },
      message: "User registered successfully",
    });
  } catch (error) {
    console.error("Registration Error:", error);
    res.status(500).json({ message: "Internal Server Error" });
  }
};

/**
 * @desc Login user
 * @route POST /api/auth/login
 * @access Public
 */
const login = async (req, res) => {
  const { email, password } = req.body;

  try {
    if (!email || !password) {
      return res.status(400).json({ message: "All fields are required" });
    }

    // Check if user exists
    const foundUser = await User.findOne({ email }).exec();

    if (!foundUser) {
      return res.status(401).json({ message: "Invalid credentials" });
    }

    // Check if user is admin
    if (!foundUser.roles.includes("admin")) {
      return res.status(403).json({ message: "Access denied" });
    }

    // Validate password
    const match = await bcrypt.compare(password, foundUser.password);
    if (!match) {
      return res.status(401).json({ message: "Invalid credentials" });
    }

    // Generate access token
    const token = generateToken(foundUser);

    // Generate refresh token
    const refreshToken = jwt.sign(
      { email: foundUser.email },
      process.env.REFRESH_TOKEN_SECRET,
      { expiresIn: "7d" }
    );

    // Set secure cookie with refresh token
    res.cookie("jwt", refreshToken, {
      httpOnly: true,
      secure: true,
      sameSite: "Strict",
      maxAge: 7 * 24 * 60 * 60 * 1000, // 7 days
    });

    return res.status(200).json({
      token,
      user: {
        id: foundUser.id,
        name: foundUser.name,
        email: foundUser.email,
        // role: foundUser.role,
      },
      message: "Logged in successfully",
    });
  } catch (error) {
    console.error("Login Error:", error);
    res.status(500).json({ message: "Internal Server Error" });
  }
};

/**
 * @desc Get logged-in user profile
 * @route GET /api/auth/profile
 * @access Private
 */
const getProfile = async (req, res) => {
  try {
    const user = await User.findById(req.user.id)
      .populate("currentLevel", "game level config") // Populate level details
      .lean();

    if (!user) {
      return res.status(404).json({ message: "User not found" });
    }

    // Build base profile response
    const profile = {
      id: user._id,
      name: user.name,
      email: user.email,
      profilePicture: user.profilePicture,
      lastUpdated: user.updatedAt,
      // role: user.role,
      currentLevel: user.currentLevel || null,
      currentScore: user.currentScore,
      totalScore: user.totalScore,
      currentRound: user.currentRound,
      isLevelCompleted: user.isLevelCompleted,
      isGameCompleted: user.isGameCompleted,
      fluttermoji: user.fluttermoji || null,
    };

    // Only add player-specific fields if the role is "player"
    // if (user.role === "player") {
    //   profile.currentLevel = user.currentLevel || null;
    //   profile.currentScore = user.currentScore;
    //   profile.totalScore = user.totalScore;
    //   profile.currentRound = user.currentRound;
    //   profile.isLevelCompleted = user.isLevelCompleted;
    //   profile.isGameCompleted = user.isGameCompleted;
    // }

    return res.status(200).json({
      user: profile,
      message: "User profile details get successfully",
    });
  } catch (error) {
    console.error("Profile Fetch Error:", error);
    return res.status(500).json({ message: "Internal Server Error" });
  }
};

/**
 * @desc Update logged-in user profile including avatar
 * @route PUT /api/auth/profile
 * @access Private
 */
const updateProfile = async (req, res) => {
  const {
    name,
    email,
    currentLevel,
    currentScore,
    totalScore,
    currentRound,
    fluttermoji,
  } = req.body;

  try {
    const user = await User.findById(req.user.id);
    if (!user) {
      return res.status(404).json({ message: "User not found" });
    }

    // Handle image upload to GCS
    // if (req.file) {
      //   try {
        //     const uploadedUrl = await uploadToGCS(req.file);
        //     profilePicture = uploadedUrl;
        //   } catch (err) {
          //     console.error("Image upload failed:", err);
          //     return res
          //       .status(500)
          //       .json({ message: "Image upload failed", error: err.message });
          //   }
          // }
          
    // ✅ If banner uploaded, construct the full URL
    let profilePicture = user.profilePicture;
    if (req.file) {
      const uploadedUrl = `${req.protocol}://${req.get("host")}/uploads/profileImages/${req.file.filename}`;
      profilePicture = uploadedUrl;
    }

    // Validate and update currentLevel if provided
    if ("currentLevel" in req.body) {
      if (currentLevel === null || currentLevel === "null" || currentLevel === "") {
        user.currentLevel = null;
      } else {
        const levelData = await GameLevel.findById(currentLevel);
        if (!levelData) {
          return res.status(400).json({ message: "Invalid game or level" });
        }
        user.currentLevel = levelData._id;
      }
    }

    // Update user fields
    user.name = name || user.name;
    user.email = email || user.email;
    user.currentScore = currentScore || user.currentScore;
    user.totalScore = totalScore || user.totalScore;
    user.currentRound = currentRound || user.currentRound;
    user.profilePicture = profilePicture;

    if (fluttermoji) {
      user.fluttermoji = fluttermoji;
    }

    await user.save();

    const updatedUser = await User.findById(user._id)
      .populate("currentLevel", "game level config")
      .lean();

    // Build base profile response
    const profile = {
      id: updatedUser._id,
      name: updatedUser.name,
      email: updatedUser.email,
      profilePicture: updatedUser.profilePicture,
      lastUpdated: updatedUser.updatedAt,
      // role: updatedUser.role,
      currentLevel: updatedUser.currentLevel || null,
      currentScore: updatedUser.currentScore,
      totalScore: updatedUser.totalScore,
      currentRound: updatedUser.currentRound,
      isLevelCompleted: updatedUser.isLevelCompleted,
      isGameCompleted: updatedUser.isGameCompleted,
      fluttermoji: updatedUser.fluttermoji || null,
    };

    // Only add player-specific fields if the role is "player"
    // if (updatedUser.role === "player") {
    //   profile.currentLevel = updatedUser.currentLevel || null;
    //   profile.currentScore = updatedUser.currentScore;
    //   profile.totalScore = updatedUser.totalScore;
    //   profile.currentRound = updatedUser.currentRound;
    //   profile.isLevelCompleted = updatedUser.isLevelCompleted;
    //   profile.isGameCompleted = updatedUser.isGameCompleted;
    //   profile.fluttermoji =  updatedUser.fluttermoji || null;
    // }

    return res.status(200).json({
      user: profile,
      message: "Profile updated successfully",
    });
  } catch (error) {
    console.error("Profile Update Error:", error);
    return res.status(500).json({ message: "Internal Server Error" });
  }
};

/**
 * @desc Refresh token
 * @route GET /api/auth/refresh
 * @access Public - because access token has expired
 */
const refreshToken = (req, res) => {
  const cookies = req.cookies;

  console.log("cookies", cookies);

  if (!cookies?.jwt) return res.status(401).json({ message: "Unauthorized" });

  const refreshToken = cookies.jwt;

  jwt.verify(
    refreshToken,
    process.env.REFRESH_TOKEN_SECRET,
    asyncHandler(async (err, decoded) => {
      if (err) return res.status(403).json({ message: "Forbidden" });

      const foundUser = await User.findOne({
        email: decoded.email,
      }).exec();

      if (!foundUser) return res.status(401).json({ message: "Unauthorized" });

      const token = generateToken(foundUser);

      res.json({ token });
    })
  );
};

/**
 * @desc Add user
 * @route POST /api/auth/add-user
 * @access Public
 */
const addUser = async (req, res) => {
  const { name, email, role } = req.body;

  try {
    // Check if user already exists
    let existingUser = await User.findOne({ email });

    if (existingUser) {
      return res.status(400).json({ message: "User already exists" });
    }

    // Create user instance
    const newUser = new User({
      name,
      email,
      password: "null", // Set a default password or handle it differently
      roles: [role || "player"],  // Default to "player" if no role is provided
    });

    await newUser.save();

    return res.status(201).json({
      user: { id: newUser.id, name: newUser.name, email: newUser.email },
      message: "User registered successfully",
    });
  } catch (error) {
    console.error("Registration Error:", error);
    res.status(500).json({ message: "Internal Server Error" });
  }
};

/**
 * @desc Forgot password
 * @route POST /api/auth/forgot-password
 * @access Private
 */
const forgotPassword = async (req, res) => {
  try {
    const { email } = req.body;

    const user = await User.findOne({ email });
    if (!user) return res.status(404).json({ message: "User not found" });

    const existingToken = await PasswordResetToken.findOne({
      userId: user._id,
    });
    if (existingToken) await existingToken.deleteOne();

    const token = crypto.randomBytes(32).toString("hex");
    const hashedToken = crypto.createHash("sha256").update(token).digest("hex");

    await new PasswordResetToken({
      userId: user._id,
      token: hashedToken,
      expiresAt: Date.now() + 15 * 60 * 1000, // 15 minutes
    }).save();

    const resetLink = `${process.env.APP_BASE_URL}/reset-password?token=${token}&email=${email}`;
    // const resetLink = `${req.protocol}://${req.get(
    //   "host"
    // )}/reset-password?token=${token}&email=${email}`;

    await sendTemplatedEmail(
      user.email,
      "Reset Your Password",
      "resetPassword",
      {
        name: user.name,
        resetLink: resetLink,
      }
    )
    .then(() => console.log("Reset email sent"))
    .catch(err => console.error("Email error:", err));

    return res.status(200).json({ message: "If that email exists, a reset link was sent." });
  } catch (error) {
    console.error("Logout Error:", error);
    res.status(500).json({ message: "Internal Server Error" });
  }
};

/**
 * @desc Reset password
 * @route POST /api/auth/reset-password
 * @access Private
 */
const resetPassword = async (req, res) => {
  try {
    const { token, email, newPassword } = req.body;

    const user = await User.findOne({ email });
    if (!user) return res.status(400).json({ message: "Invalid email" });

    const storedToken = await PasswordResetToken.findOne({ userId: user._id });
    if (!storedToken || storedToken.expiresAt < Date.now()) {
      return res.status(400).json({ message: "Token expired or invalid" });
    }

    const isValid =
      storedToken.token ===
      crypto.createHash("sha256").update(token).digest("hex");
    if (!isValid)
      return res.status(400).json({ message: "Invalid or expired token" });

    user.password = await bcrypt.hash(newPassword, 12);
    await user.save();
    await storedToken.deleteOne();

    return res
      .status(200)
      .json({ message: "Password has been reset successfully." });
  } catch (error) {
    console.error("Logout Error:", error);
    res.status(500).json({ message: "Internal Server Error" });
  }
};

/**
 * @desc Logout user
 * @route POST /api/auth/logout
 * @access Private
 */
const logout = async (req, res) => {
  try {
    const cookies = req.cookies;
    if (!cookies?.jwt) return res.sendStatus(204); //No content
    res.clearCookie("jwt", { httpOnly: true, sameSite: "None", secure: true });

    res.status(200).json({ message: "Logged out successfully" });
  } catch (error) {
    console.error("Logout Error:", error);
    res.status(500).json({ message: "Internal Server Error" });
  }
};

/**
 * Generate JWT Token
 * @param {string} user - The user ID
 * @returns {string} JWT Token
 */
const generateToken = (user) => {
  if (!process.env.ACCESS_TOKEN_SECRET) {
    throw new Error("JWT_SECRET is not defined in environment variables.");
  }
  // Generate token with user ID and role
  return jwt.sign(
    { user: { id: user._id, role: user.roles } },
    process.env.ACCESS_TOKEN_SECRET,
    {
      expiresIn: "1h", // Use a readable format instead of 3600
    }
  );
};

export default {
  register,
  login,
  getProfile,
  updateProfile,
  logout,
  refreshToken,
  addUser,
  forgotPassword,
  resetPassword,
};
