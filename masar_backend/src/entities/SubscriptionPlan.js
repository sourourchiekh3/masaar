const { EntitySchema } = require('typeorm');

const SubscriptionPlan = new EntitySchema({
  name: 'SubscriptionPlan',
  tableName: 'subscription_plans',
  columns: {
    id: { primary: true, type: 'uuid', generated: 'uuid' },
    name: { type: 'varchar' },                // Mensuel/Trimestriel/Semestriel/Annuel
    durationMonths: { type: 'int' },
    priceCents: { type: 'int' },
    currency: { type: 'varchar', default: 'SAR' },
    isActive: { type: 'boolean', default: true },
    createdAt: { type: 'timestamptz', createDate: true }
  }
});

module.exports = SubscriptionPlan;
