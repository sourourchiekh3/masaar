const { EntitySchema } = require('typeorm');

const Meal = new EntitySchema({
  name: 'Meal',
  tableName: 'meals',
  columns: {
    id:          { primary: true, type: 'int', generated: true },
    title:       { type: 'varchar' },
    description: { type: 'text', nullable: true },
    calories:    { type: 'int', nullable: true },
    protein:     { type: 'float', nullable: true },
    carbs:       { type: 'float', nullable: true },
    fat:         { type: 'float', nullable: true },
    image_url:   { type: 'varchar', nullable: true },
    created_at:  { type: 'timestamptz', createDate: true },
  },
});

module.exports = Meal;
