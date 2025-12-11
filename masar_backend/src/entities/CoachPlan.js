const { EntitySchema } = require('typeorm');

const CoachPlan = new EntitySchema({
  name: 'CoachPlan',
  tableName: 'coach_plans',
  columns: {
    id:         { primary: true, type: 'int', generated: true },
    title:      { type: 'varchar' },
    goal:       { type: 'varchar', nullable: true },
    days:       { type: 'int', default: 7 },
    created_at: { type: 'timestamptz', createDate: true },
  },
});

module.exports = CoachPlan;
