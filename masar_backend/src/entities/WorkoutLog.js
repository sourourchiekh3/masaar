// src/entities/WorkoutLog.js
const { EntitySchema } = require('typeorm');

const WorkoutLog = new EntitySchema({
  name: 'WorkoutLog',
  tableName: 'workout_logs',
  columns: {
    id: { primary: true, type: 'uuid', generated: 'uuid' },
    doneAt: { type: 'timestamptz', default: () => 'CURRENT_TIMESTAMP' },
    durationSec: { type: 'int', nullable: true },
    completed: { type: 'boolean', default: true },
    createdAt: { type: 'timestamptz', createDate: true },
  },
  relations: {
    user: {
      type: 'many-to-one',
      target: 'User',
      eager: true,
      onDelete: 'CASCADE',
    },
    workout: {
      type: 'many-to-one',
      target: 'Workout', // suppose que tu as déjà entity Workout
      eager: true,
      onDelete: 'SET NULL',
    },
  },
});

module.exports = WorkoutLog;
