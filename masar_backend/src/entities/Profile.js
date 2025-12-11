// src/entities/Profile.js
const { EntitySchema } = require('typeorm');

const Profile = new EntitySchema({
  name: 'Profile',
  tableName: 'profiles',
  columns: {
    id: { primary: true, type: 'uuid', generated: 'uuid' },
    lang: { type: 'varchar', nullable: true },            // 'ar' | 'en'
    gender: { type: 'varchar', nullable: true },          // 'male' | 'female'
    fitnessLevel: { type: 'varchar', nullable: true },    // 'beginner' | ...
    activityLevel: { type: 'varchar', nullable: true },   // 'sedentary' | ...
    heightCm: { type: 'float', nullable: true },
    weightKg: { type: 'float', nullable: true },
    weeklyGoal: { type: 'int', nullable: true },
    onboardingDone: { type: 'boolean', default: false },
    onboardingStep: { type: 'int', default: 0 },
    answers: { type: 'jsonb', nullable: true },           // dump complet de l’onboarding si tu veux
    createdAt: { type: 'timestamptz', createDate: true },
    updatedAt: { type: 'timestamptz', updateDate: true },
  },
  relations: {
    user: {
      type: 'one-to-one',
      target: 'User',
      joinColumn: true,      // crée userId unique
      eager: true,
      onDelete: 'CASCADE',
    },
  },
});

module.exports = Profile;
