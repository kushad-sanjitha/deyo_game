import multer from "multer";
import path from "path";
import fs from "fs";

// Helper to create dynamic storage paths
const getStorage = (folderName = "uploads") => {
  return multer.diskStorage({
    destination: (req, file, cb) => {
      const uploadPath = path.join("./uploads", folderName);
      try {
        fs.mkdirSync(uploadPath, { recursive: true });
        cb(null, uploadPath);
      } catch (error) {
        console.error(`Failed to create upload directory ${uploadPath}:`, error);
        cb(error);
      }
    },
    filename: (req, file, cb) => {
      const ext = path.extname(file.originalname);
      const name = file.fieldname || "file";
      const userId = req.user?.id || "guest";
      cb(null, `${name}_${userId}_${Date.now()}${ext}`);
    },
  });
};

// File filter to allow only images
const imageFilter = (req, file, cb) => {
  const filetypes = /jpeg|jpg|png|gif|svg/;
  const extname = filetypes.test(path.extname(file.originalname).toLowerCase());
  const mimetype = filetypes.test(file.mimetype);

  if (mimetype && extname) {
    return cb(null, true);
  } else {
    cb(new Error("Only image files are allowed!"));
  }
};

// Factory to create uploaders with different folder targets
const createUploader = (folder = "") =>
  multer({
    storage: getStorage(folder),
    fileFilter: imageFilter,
    limits: { fileSize: 1024 * 1024 * 5 }, // 5MB
  });

export default createUploader;