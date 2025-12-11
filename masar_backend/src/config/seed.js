const { AppDataSource } = require('./data-source');
const SubscriptionPlan = require('../entities/SubscriptionPlan');

async function seed() {
  const repo = AppDataSource.getRepository(SubscriptionPlan);
  const count = await repo.count();
  if (count > 0) return;

  const plans = [
    { name: 'Mensuel',     durationMonths: 1,  priceCents: 1999,  currency: 'SAR' },
    { name: 'Trimestriel', durationMonths: 3,  priceCents: 5499,  currency: 'SAR' },
    { name: 'Semestriel',  durationMonths: 6,  priceCents: 9999,  currency: 'SAR' },
    { name: 'Annuel',      durationMonths: 12, priceCents: 17999, currency: 'SAR' }
  ];
  await repo.save(plans.map(p => repo.create(p)));
  console.log('Seed: plans créés ✅');
}

module.exports = { seed };
