const { AppDataSource } = require('../config/data-source');
const Subscription = require('../entities/Subscription');

async function createSubscription(user, plan) {
  const repo = AppDataSource.getRepository(Subscription);
  const sub = repo.create({
    user,
    plan,
    status: 'unpaid',
    startAt: null,
    endAt: null
  });
  return repo.save(sub);
}

module.exports = { createSubscription };
