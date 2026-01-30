import { Storage } from '@google-cloud/storage';
import { v4 as uuidv4 } from 'uuid';

const storage = new Storage({
  keyFilename: process.env.GCS_KEY_FILE || './google-cloud-key.json'
});

const bucket = storage.bucket(process.env.GCS_BUCKET_NAME);

const uploadToGCS = (file) => {
  return new Promise((resolve, reject) => {
    const uniqueFilename = `${Date.now()}-${uuidv4()}-${file.originalname}`;
    const blob = bucket.file(uniqueFilename);
    const blobStream = blob.createWriteStream({
      resumable: false,
      metadata: {
        contentType: file.mimetype
      }
    });

    blobStream.on('error', err => reject(err));
    blobStream.on('finish', async () => {
      try {
        // await blob.makePublic();
        const publicUrl = `https://storage.googleapis.com/${bucket.name}/${blob.name}`;
        resolve(publicUrl);
      } catch (err) {
        reject(new Error('Failed to make file public'));
      }
    });
    
    blobStream.end(file.buffer);
  });
};

export default uploadToGCS;
