// src/entities/WeightLog.js
const { EntitySchema } = require('typeorm');

const WeightLog = new EntitySchema({
  name: 'WeightLog',
  tableName: 'weight_logs',
  columns: {
    id: { primary: true, type: 'uuid', generated: 'uuid' },
    date: { type: 'date' },
    weightKg: { type: 'numeric' },
    createdAt: { type: 'timestamptz', createDate: true },
  },
  relations: {
    user: { type: 'many-to-one', target: 'User', eager: true, onDelete: 'CASCADE' },
  },
});

module.exports = WeightLog;
