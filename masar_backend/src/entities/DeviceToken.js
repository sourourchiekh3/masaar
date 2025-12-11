const { EntitySchema } = require('typeorm');

const DeviceToken = new EntitySchema({
  name: 'DeviceToken',
  tableName: 'device_tokens',
  columns: {
    id: { primary: true, type: 'uuid', generated: 'uuid' },
    token: { type: 'varchar' },
    platform: { type: 'varchar', nullable: true }, // 'android' | 'ios'
    createdAt: { type: 'timestamptz', createDate: true },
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

module.exports = DeviceToken;
