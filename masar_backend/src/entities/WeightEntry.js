// src/entities/WeightEntry.js
const { EntitySchema } = require('typeorm');

const WeightEntry = new EntitySchema({
  name: 'WeightEntry',
  tableName: 'weight_entries',
  columns: {
    id: { primary: true, type: 'uuid', generated: 'uuid' },
    date: { type: 'date' },
    weightKg: { type: 'float' }, // ou 'numeric' si tu préfères
    createdAt: { type: 'timestamptz', createDate: true },
  },
  relations: {
    user: {
      type: 'many-to-one',
      target: 'User',
      eager: true,
      onDelete: 'CASCADE',
    },
  },
});

module.exports = WeightEntry;
