// src/controllers/dashboard.controller.js
const { AppDataSource } = require('../config/data-source');
const Profile = require('../entities/Profile');
const Subscription = require('../entities/Subscription');
const WeightEntry = require('../entities/WeightEntry');
const WorkoutLog = require('../entities/WorkoutLog');

async function getDashboard(req, res) {
  try {
    const userId = req.user.id;

    const profileRepo = AppDataSource.getRepository(Profile);
    const subRepo = AppDataSource.getRepository(Subscription);
    const weightRepo = AppDataSource.getRepository(WeightEntry);
    const logRepo = AppDataSource.getRepository(WorkoutLog);

    const [profile, activeSub, weights, workoutLogs] = await Promise.all([
      // profil
      profileRepo.findOne({
        where: { user: { id: userId } },
      }),

      // dernière subscription active
      subRepo.findOne({
        where: { user: { id: userId }, status: 'active' },
        order: { startAt: 'DESC' },
        relations: { plan: true },
      }),

      // historique poids (max 52 mesures)
      weightRepo.find({
        where: { user: { id: userId } },
        order: { date: 'ASC' },
        take: 52,
      }),

      // derniers workouts (max 50)
      logRepo.find({
        where: { user: { id: userId } },
        order: { doneAt: 'DESC' },
        take: 50,
      }),
    ]);

    return res.json({
      profile,
      subscription: activeSub,
      weightHistory: weights,
      workoutLogs,
    });
  } catch (e) {
    console.error('getDashboard error', e);
    return res.status(500).json({ error: e.message || String(e) });
  }
}

module.exports = { getDashboard };
