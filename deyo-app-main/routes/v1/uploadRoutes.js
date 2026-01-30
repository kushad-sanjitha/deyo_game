const express = require('express');
const uploadMiddleware = require('../../middlewares/uploadMiddleware');
const { uploadImage } = require('../../controllers/uploadController');
const router = express.Router();

router.post('/', uploadMiddleware, uploadImage);

export default router;
