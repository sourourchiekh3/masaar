// src/entities/UserPlan.js
const { EntitySchema } = require('typeorm');

const UserPlan = new EntitySchema({
  name: 'UserPlan',
  tableName: 'user_plans',
  columns: {
    id: { primary: true, type: 'uuid', generated: 'uuid' },
    startDate: { type: 'date' },
    isActive: { type: 'boolean', default: true },
    createdAt: { type: 'timestamptz', createDate: true },
  },
  relations: {
    user:   { type: 'many-to-one', target: 'User', eager: true, onDelete: 'CASCADE' },
    plan:   { type: 'many-to-one', target: 'CoachPlan', eager: true, onDelete: 'SET NULL' }, // CoachPlan = ton plan “coach” (régime+workout)
  },
});

module.exports = UserPlan;
