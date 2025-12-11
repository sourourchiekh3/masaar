// src/entities/ClientPlan.js
const { EntitySchema } = require('typeorm');

const ClientPlan = new EntitySchema({
  name: 'ClientPlan',
  tableName: 'client_plans',
  columns: {
    id:       { primary: true, type: 'uuid', generated: 'uuid' },
    type:     { type: 'varchar' },       // 'diet' | 'workout'
    startAt:  { type: 'timestamptz' },
    createdAt:{ type: 'timestamptz', createDate: true },
  },
  relations: {
    user: {
      type: 'many-to-one',
      target: 'User',
      eager: true,
      onDelete: 'CASCADE',
    },
    coach: {
      type: 'many-to-one',
      target: 'User',
      eager: true,
      nullable: true,
      onDelete: 'SET NULL',
      joinColumn: { name: 'coachId' },
    },
    coachPlan: {
      type: 'many-to-one',
      target: 'CoachPlan',
      eager: true,
      onDelete: 'CASCADE',
      joinColumn: { name: 'coachPlanId' },
    },
  },
});

module.exports = ClientPlan;
