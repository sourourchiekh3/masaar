const { EntitySchema } = require('typeorm');

const User = new EntitySchema({
  name: 'User',
  tableName: 'users',
  columns: {
    id: { primary: true, type: 'uuid', generated: 'uuid' },
    email: { type: 'varchar', unique: true },
    passwordHash: { type: 'varchar' },
    fullName: { type: 'varchar' },
    role: { type: 'varchar', default: 'client' }, // client|coach|admin
    createdAt: { type: 'timestamptz', createDate: true },
    updatedAt: { type: 'timestamptz', updateDate: true }
  },
  relations: {
    subscriptions: { type: 'one-to-many', target: 'Subscription', inverseSide: 'user' },
    payments: { type: 'one-to-many', target: 'Payment', inverseSide: 'user' }
  }
});

module.exports = User;
