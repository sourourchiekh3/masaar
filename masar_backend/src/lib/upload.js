// src/lib/upload.js
const path = require('path');
const fs = require('fs');
const multer = require('multer');

const uploadRoot = path.join(__dirname, '..', '..', 'uploads');

if (!fs.existsSync(uploadRoot)) {
  fs.mkdirSync(uploadRoot, { recursive: true });
}

const storage = multer.diskStorage({
  destination: function (_req, _file, cb) {
    cb(null, uploadRoot);
  },
  filename: function (req, file, cb) {
    const prefix = req.params.prefix || 'file';
    const ext = path.extname(file.originalname || '');
    const name = `${prefix}-${Date.now()}-${Math.random()
      .toString(36)
      .slice(2)}${ext}`;
    cb(null, name);
  },
});

const upload = multer({ storage });

module.exports = { upload, uploadRoot };
