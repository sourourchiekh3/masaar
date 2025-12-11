// src/services/notifications.service.js
const admin = require('firebase-admin');
const { AppDataSource } = require('../config/data-source');
const PushToken = require('../entities/PushToken');

if (!admin.apps.length) {
  admin.initializeApp({
    credential: admin.credential.cert(
      require('../../firebase-service-account.json.json')
    ),
  });
}

async function sendToUserIds(userIds, { title, body, data = {} }) {
  if (!userIds || userIds.length === 0) return;

  const repo = AppDataSource.getRepository(PushToken);

  const rows = await repo
    .createQueryBuilder('t')
    .where('t.userId IN (:...ids)', { ids: userIds })
    .getMany();

  const tokens = rows.map((r) => r.token).filter(Boolean);
  if (!tokens.length) return;

  await admin.messaging().sendMulticast({
    tokens,
    notification: { title, body },
    data,
  });
}

module.exports = { sendToUserIds };
