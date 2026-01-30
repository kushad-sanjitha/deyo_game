import multer from "multer";
import path from "path";
import fs from "fs";

// Helper to create dynamic storage paths
const getStorage = (folderName = "uploads") => {
  return multer.diskStorage({
    destination: (req, file, cb) => {
      const uploadPath = path.join("./uploads", folderName);
      fs.mkdirSync(uploadPath, { recursive: true }); // create folder if not exist
      cb(null, uploadPath);
    },
    filename: (req, file, cb) => {
      const ext = path.extname(file.originalname);
      const name = file.fieldname || "audio";
      const userId = req.user?.id || "guest";
      cb(null, `${name}_${userId}_${Date.now()}${ext}`);
    },
  });
};

// File filter to allow only mp3/mpeg audio
const audioFilter = (req, file, cb) => {
  const filetypes = /mp3|mpeg/;
  const extname = filetypes.test(path.extname(file.originalname).toLowerCase());
  const mimetype = filetypes.test(file.mimetype);

  if (mimetype && extname) {
    cb(null, true);
  } else {
    cb(new Error("Only MP3 audio files are allowed!"));
  }
};

// Factory to create audio uploader with custom folder
const createAudioUploader = (folder = "audios") =>
  multer({
    storage: getStorage(folder),
    fileFilter: audioFilter,
    limits: { fileSize: 1024 * 1024 * 10 }, // 10MB limit for audio files
  });

export default createAudioUploader;
