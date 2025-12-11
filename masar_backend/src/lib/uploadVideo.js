// src/lib/uploadVideo.js
const multer = require('multer');
const path = require('path');
const fs = require('fs');

const uploadDir = path.join(__dirname, '..', '..', 'uploads', 'videos');
if (!fs.existsSync(uploadDir)) {
  fs.mkdirSync(uploadDir, { recursive: true });
}

const storage = multer.diskStorage({
  destination: (_, __, cb) => cb(null, uploadDir),
  filename: (_, file, cb) => {
    const ext = path.extname(file.originalname);
    const name = `${Date.now()}-${Math.round(Math.random() * 1e6)}${ext}`;
    cb(null, name);
  },
});

function fileFilter(_, file, cb) {
  console.log(
    'uploadVideo mimetype =',
    file.mimetype,
    'name =',
    file.originalname
  );

  const mime = (file.mimetype || '').toLowerCase();
  const ext = path.extname(file.originalname || '').toLowerCase();

  const allowedExt = ['.mp4', '.mov', '.m4v', '.avi', '.mkv', '.webm', '.3gp'];

  const okMime = mime.startsWith('video/');
  const okExt = allowedExt.includes(ext);

  if (okMime || okExt) {
    return cb(null, true);
  }

  return cb(new Error('Invalid file type'));
}

const uploadVideo = multer({ storage, fileFilter });

module.exports = { uploadVideo };
