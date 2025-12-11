const { AppDataSource } = require('../config/data-source');
const Payment = require('../entities/Payment');

async function createMockCheckout(user, sub) {
  const repo = AppDataSource.getRepository(Payment);
  const p = repo.create({
    user,
    subscription: sub,
    amountCents: sub.plan.priceCents,
    currency: sub.plan.currency,
    provider: 'mock',
    status: 'pending',
    externalId: null,
    metadata: { note: 'DEV ONLY - replace with real provider later' }
  });
  const saved = await repo.save(p);
  const paymentUrl = `https://example.com/mockpay/${saved.id}`; // placeholder
  return { payment: saved, paymentUrl };
}

module.exports = { createMockCheckout };
