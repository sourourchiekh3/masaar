const { EntitySchema } = require('typeorm');

const PasswordReset = new EntitySchema({
  name: 'PasswordReset',
  tableName: 'password_resets',
  columns: {
    id: { primary: true, type: 'uuid', generated: 'uuid' },
    token: { type: 'varchar', unique: true },
    expiresAt: { type: 'timestamptz' },
    usedAt: { type: 'timestamptz', nullable: true },
    createdAt: { type: 'timestamptz', createDate: true },
  },
  relations: {
    user: { type: 'many-to-one', target: 'User', eager: true, onDelete: 'CASCADE' },
  },
});

module.exports = PasswordReset;
