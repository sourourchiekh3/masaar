const { EntitySchema } = require('typeorm');

const Payment = new EntitySchema({
  name: 'Payment',
  tableName: 'payments',
  columns: {
    id: { primary: true, type: 'uuid', generated: 'uuid' },
    provider: { type: 'varchar' },             // 'paytabs'
    providerRef: { type: 'varchar', nullable: true }, // tran_ref
    amountCents: { type: 'int' },
    currency: { type: 'varchar' },
    status: { type: 'varchar', default: 'pending' }, // pending|paid|failed|refunded
    rawResponse: { type: 'jsonb', nullable: true },
    createdAt: { type: 'timestamptz', createDate: true },
    updatedAt: { type: 'timestamptz', updateDate: true },
  },
  relations: {
    user: {
      type: 'many-to-one',
      target: 'User',
      eager: true,
      onDelete: 'CASCADE',
    },
    subscription: {
      type: 'many-to-one',
      target: 'Subscription',
      eager: true,
      onDelete: 'SET NULL',
    },
  },
});

module.exports = Payment;
