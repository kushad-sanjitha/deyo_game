// middlewares/validateLevelUpdate.js
import Joi from "joi";

const levelConfigSchema = Joi.object({
  totalRounds: Joi.number().integer().min(0),
  gridSize: Joi.number().integer().min(0),
  timeLimit: Joi.number().integer().min(0),
  // relisteningAllowed: Joi.number().integer().min(0),
  score: Joi.number().integer().min(0),
  backgroundImage: Joi.string(),
}).min(1); // Require at least one field

const validateLevelUpdate = (req, res, next) => {
  const rawData = {
    totalRounds: req.body.totalRounds,
    gridSize: req.body.gridSize,
    timeLimit: req.body.timeLimit,
    // relisteningAllowed: req.body.relisteningAllowed,
    score: req.body.score,
    backgroundImage: req.file
      ? `/uploads/${req.file.filename}`
      : req.body.backgroundImage?.trim(),
  };

  const sanitizedData = {};
  Object.entries(rawData).forEach(([key, value]) => {
    if (value !== undefined && value !== "") {
      sanitizedData[key] =
        ["totalRounds", "gridSize", "timeLimit", "score"].includes(key)
          ? Number(value)
          : value;
    }
  });

  const { error, value } = levelConfigSchema.validate(sanitizedData, {
    abortEarly: false,
    allowUnknown: false,
    stripUnknown: true,
  });

  if (error) {
    return res.status(400).json({
      message: "Validation failed",
      errors: error.details.map((err) => err.message),
    });
  }

  req.validatedConfig = value;
  next();
};

export default validateLevelUpdate;
