const { EntitySchema } = require('typeorm');

const CoachPlanItem = new EntitySchema({
  name: 'CoachPlanItem',
  tableName: 'coach_plan_items',
  columns: {
    id:          { primary: true, type: 'int', generated: true },
    plan_id:     { type: 'int' },          // FK vers coach_plans.id
    day_index:   { type: 'int' },
    type:        { type: 'varchar' },      // 'meal' | 'workout'
    ref_id:      { type: 'int' },
    order_index: { type: 'int', default: 0 },
  },
  relations: {
    plan: {
      type: 'many-to-one',
      target: 'CoachPlan',
      joinColumn: { name: 'plan_id' },
      onDelete: 'CASCADE',
    },
  },
});

module.exports = CoachPlanItem;
