const { AppDataSource } = require('../config/data-source');
const DeviceToken = require('../entities/DeviceToken');

async function upsertMyFcmToken(req, res) {
  const { token, platform } = req.body || {};
  if (!token) {
    return res.status(400).json({ error: 'token required' });
  }

  const repo = AppDataSource.getRepository(DeviceToken);

  // éviter les doublons exacts
  let dt = await repo.findOne({
    where: { token, user: { id: req.user.id } },
  });

  if (!dt) {
    dt = repo.create({
      token,
      platform: platform || 'android',
      user: req.user,
    });
  } else {
    dt.platform = platform || dt.platform;
  }

  await repo.save(dt);
  return res.json({ ok: true });
}

module.exports = { upsertMyFcmToken };
