import uploadToGCS from "../utils/gcsHelper.js";

const uploadImage = async (req, res) => {
  try {
    if (!req.file) {
      return res.status(400).json({ error: 'No file uploaded' });
    }

    const publicUrl = await uploadToGCS(req.file);
    res.status(200).json({
      message: 'File uploaded successfully',
      url: publicUrl
    });
    
  } catch (error) {
    console.error('Upload error:', error);
    res.status(500).json({ 
      error: error.message || 'Failed to upload file' 
    });
  }
};

export default { uploadImage };
