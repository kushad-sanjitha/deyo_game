import multer from 'multer';
const upload = multer({
  storage: multer.memoryStorage(),
  limits: { fileSize: 5 * 1024 * 1024 } // 5MB
});

// Accept any single file (field name can be anything)
export default upload.fields([
  { name: 'profilePicture', maxCount: 1 },
  { name: 'backgroundImage', maxCount: 1 },
  { name: 'banner', maxCount: 1 }
]);