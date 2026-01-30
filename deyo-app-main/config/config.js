import dotenv from "dotenv";

// Load .env file
dotenv.config();

const ENV = process.env.NODE_ENV || "development";

const configs = {
  development: {
    baseUrl: process.env.APP_BASE_URL || "http://localhost:8000",
    mongoUri: process.env.MONGO_URI || "mongodb://localhost:27017/deyo-dev",
    jwtSecret: process.env.JWT_SECRET || "dev-secret",
  },
  production: {
    baseUrl: process.env.APP_BASE_URL || "https://deyoapp.com",
    mongoUri: process.env.MONGO_URI,
    jwtSecret: process.env.JWT_SECRET,
  },
  staging: {
    baseUrl: process.env.APP_BASE_URL || "https://staging.deyoapp.com",
    mongoUri: process.env.MONGO_URI,
    jwtSecret: process.env.JWT_SECRET,
  },
};

export const AppConfig = configs[ENV];
