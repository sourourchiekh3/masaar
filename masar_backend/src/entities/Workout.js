const { EntitySchema } = require('typeorm');

const Workout = new EntitySchema({
  name: 'Workout',
  tableName: 'workouts',
  columns: {
    id:           { primary: true, type: 'int', generated: true },
    title:        { type: 'varchar' },
    description:  { type: 'text', nullable: true },
    duration_min: { type: 'int', nullable: true },
    level:        { type: 'varchar', nullable: true },
    video_url:    { type: 'varchar', nullable: true },
    image_url:    { type: 'varchar', nullable: true },
    created_at:   { type: 'timestamptz', createDate: true },
  },
});

module.exports = Workout;
