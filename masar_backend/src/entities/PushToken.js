// src/entities/PushToken.js
const { EntitySchema } = require('typeorm');

const PushToken = new EntitySchema({
  name: 'PushToken',
  tableName: 'push_tokens',
  columns: {
    id: { primary: true, type: 'uuid', generated: 'uuid' },
    token: { type: 'varchar' },
    platform: { type: 'varchar', nullable: true }, // 'android' | 'ios' | 'web'
    createdAt: { type: 'timestamptz', createDate: true },
    updatedAt: { type: 'timestamptz', updateDate: true },
  },
  relations: {
    user: {
      type: 'many-to-one',
      target: 'User',
      onDelete: 'CASCADE',
      eager: true,
    },
  },
});

module.exports = PushToken;
