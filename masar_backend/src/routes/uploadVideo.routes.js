// src/routes/uploadVideo.routes.js
const { Router } = require('express');
const { uploadVideo } = require('../lib/uploadVideo');
const { authMiddleware } = require('../middlewares/auth');
// éventuellement requireRole('admin') si tu veux limiter aux admins

const router = Router();

router.post(
  '/admin/upload-video',
  authMiddleware,
  uploadVideo.single('file'),
  (req, res) => {
    if (!req.file) {
      return res.status(400).json({ error: 'No file uploaded' });
    }

    // si ton serveur sert /uploads en statique
    const baseUrl = `${req.protocol}://${req.get('host')}`;
    const url = `${baseUrl}/uploads/videos/${req.file.filename}`;

    res.json({ url });
  }
);

module.exports = router;
