import dotenv from "dotenv";
import express from "express";
import cookieParser from "cookie-parser";
import cors from "cors";
import bodyParser from "body-parser";
import path from "path";
import swaggerUi from "swagger-ui-express";
import { connectDB } from "./config/db.js";
import { errorHandler } from "./middlewares/errorHandler.js";
import {corsOptions} from "./config/corsOptions.js";
import { fileURLToPath } from "url";

import http from "http";
import os from "os";
import cluster from "cluster";
import YAML from "yamljs";

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

const swaggerDocument = YAML.load("./doc/swagger.yaml");

dotenv.config({
  path: `.env.${process.env.NODE_ENV || "development"}`,
});

const numCPUs = os.cpus().length;

if (cluster.isMaster) {
  console.log(`Master ${process.pid} is running`);

  // Fork workers for each CPU core
  for (let i = 0; i < numCPUs; i++) {
    cluster.fork();
  }

  cluster.on("exit", (worker, code, signal) => {
    console.log(`Worker ${worker.process.pid} died`);
  });
} else {
  const app = express();
  const server = http.createServer(app);

  // Connect to MongoDB
  connectDB();

  app.use(cookieParser());

  // Middleware
  app.use(express.json());
  app.use(cors(corsOptions));
  app.use(bodyParser.json());
  app.use(bodyParser.urlencoded({ extended: true }));
  // app.use(passport.initialize());

  // API Versioning
  app.use("/api/v1/auth", (await import("./routes/v1/authRoutes.js")).default);
  app.use("/api/v1/games", (await import("./routes/v1/gameRoutes.js")).default);
  app.use("/api/v1/levels", (await import("./routes/v1/gameLevelRoutes.js")).default);
  app.use("/api/v1/letters", (await import("./routes/v1/gameLetterRoutes.js")).default);
  app.use("/api/v1/users", (await import("./routes/v1/playerRoutes.js")).default);

  app.use("/uploads", express.static(path.join(__dirname, "uploads")));

  // Health check endpoint
  app.get("/health", (req, res) => {
    res.status(200).json({
      status: "OK",
      timestamp: new Date().toISOString(),
      uptime: process.uptime(),
      environment: process.env.NODE_ENV || "development",
      version: process.env.npm_package_version || "1.0.0"
    });
  });

  // Swagger documentation
  app.use("/api-docs", swaggerUi.serve, swaggerUi.setup(swaggerDocument));

  app.all("*", (req, res) => {
    res.status(404);
    if (req.accepts("html")) {
      res.sendFile(path.join(__dirname, "views", "404.html"));
    } else if (req.accepts("json")) {
      res.json({ message: "404 Not Found" });
    } else {
      res.type("txt").send("404 Not Found");
    }
  });

  app.use(errorHandler);

  const PORT = process.env.PORT || 8000;

  server.listen(PORT, "0.0.0.0", () =>
    console.log(
      `Server running on port ${PORT} in ${process.env.NODE_ENV} mode`
    )
  );
}
