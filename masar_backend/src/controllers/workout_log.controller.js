// src/controllers/workout_log.controller.js
const { AppDataSource } = require('../config/data-source');
const WorkoutLog = require('../entities/WorkoutLog');
const Workout = require('../entities/Workout');
const User = require('../entities/User');

async function myLogs(req, res) {
  try {
    const userId = req.user.id;
    const repo = AppDataSource.getRepository(WorkoutLog);
    const data = await repo.find({
      where: { user: { id: userId } },
      order: { doneAt: 'DESC' },
      take: 100,
    });
    res.json({ data });
  } catch (e) {
    console.error('myLogs error', e);
    res.status(500).json({ error: e.message || String(e) });
  }
}

async function logWorkout(req, res) {
  try {
    const userId = req.user.id;
    const { workoutId } = req.params;
    const { durationSec, completed } = req.body || {};

    const userRepo = AppDataSource.getRepository(User);
    const workoutRepo = AppDataSource.getRepository(Workout);
    const logRepo = AppDataSource.getRepository(WorkoutLog);

    const user = await userRepo.findOneBy({ id: userId });
    if (!user) return res.status(404).json({ error: 'User not found' });

    const workout = await workoutRepo.findOneBy({ id: workoutId });
    if (!workout) return res.status(404).json({ error: 'Workout not found' });

    const log = logRepo.create({
      user,
      workout,
      durationSec: durationSec ?? null,
      completed: completed !== false,
    });

    const saved = await logRepo.save(log);
    res.status(201).json(saved);
  } catch (e) {
    console.error('logWorkout error', e);
    res.status(500).json({ error: e.message || String(e) });
  }
}

async function logsForUser(req, res) {
  try {
    const { userId } = req.params;
    const repo = AppDataSource.getRepository(WorkoutLog);
    const data = await repo.find({
      where: { user: { id: userId } },
      order: { doneAt: 'DESC' },
    });
    res.json({ data });
  } catch (e) {
    console.error('logsForUser error', e);
    res.status(500).json({ error: e.message || String(e) });
  }
}

module.exports = { myLogs, logWorkout, logsForUser };
