const { EntitySchema } = require('typeorm');

const Subscription = new EntitySchema({
  name: 'Subscription',
  tableName: 'subscriptions',
  columns: {
    id: { primary: true, type: 'uuid', generated: 'uuid' },
    status: { type: 'varchar', default: 'unpaid' }, // active|unpaid|expired|canceled
    startAt: { type: 'timestamptz', nullable: true },
    endAt: { type: 'timestamptz', nullable: true },
    createdAt: { type: 'timestamptz', createDate: true }
  },
  relations: {
    user: { type: 'many-to-one', target: 'User', eager: true, onDelete: 'CASCADE' },
    plan: { type: 'many-to-one', target: 'SubscriptionPlan', eager: true, onDelete: 'SET NULL' }
  }
});

module.exports = Subscription;
