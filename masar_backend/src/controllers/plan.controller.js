const { AppDataSource } = require('../config/data-source');
const SubscriptionPlan = require('../entities/SubscriptionPlan');

async function list(_req, res) {
  const repo = AppDataSource.getRepository(SubscriptionPlan);
  const data = await repo.find({ where: { isActive: true }, order: { durationMonths: 'ASC' } });
  res.json({ data });
}

module.exports = { list };
