// src/controllers/notifications.controller.js
const { AppDataSource } = require('../config/data-source');
const PushToken = require('../entities/PushToken');

async function upsertMyPushToken(req, res) {
  const { token, platform } = req.body || {};
  if (!token) return res.status(400).json({ error: 'token required' });
  if (!req.user) return res.status(401).json({ error: 'unauthorized' });

  const repo = AppDataSource.getRepository(PushToken);

  // soit tu cherches par token, soit par (user, platform)
  let row = await repo.findOne({ where: { token } });

  if (!row) {
    row = repo.create({
      token,
      platform: platform || null,
      user: req.user,
    });
  } else {
    row.user = req.user;
    row.platform = platform || row.platform;
  }

  await repo.save(row);
  res.json({ ok: true });
}

async function deleteMyPushToken(req, res) {
  const { token } = req.body || {};
  if (!token) return res.status(400).json({ error: 'token required' });
  if (!req.user) return res.status(401).json({ error: 'unauthorized' });

  const repo = AppDataSource.getRepository(PushToken);
  const row = await repo.findOne({ where: { token, user: { id: req.user.id } } });
  if (row) await repo.remove(row);

  res.json({ ok: true });
}

module.exports = {
  upsertMyPushToken,
  deleteMyPushToken,
};
