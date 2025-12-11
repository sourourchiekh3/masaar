// src/controllers/weight.controller.js
const { AppDataSource } = require('../config/data-source');
const WeightEntry = require('../entities/WeightEntry');
const User = require('../entities/User');

async function listMyWeights(req, res) {
  try {
    const userId = req.user.id;
    const repo = AppDataSource.getRepository(WeightEntry);
    const data = await repo.find({
      where: { user: { id: userId } },
      order: { date: 'ASC' },
    });
    res.json({ data });
  } catch (e) {
    console.error('listMyWeights error', e);
    res.status(500).json({ error: e.message || String(e) });
  }
}

async function addMyWeight(req, res) {
  try {
    const userId = req.user.id;
    const { date, weightKg } = req.body || {};
    if (!weightKg) return res.status(400).json({ error: 'weightKg required' });

    const repo = AppDataSource.getRepository(WeightEntry);
    const userRepo = AppDataSource.getRepository(User);

    const user = await userRepo.findOneBy({ id: userId });
    if (!user) return res.status(404).json({ error: 'User not found' });

    const d = date ? new Date(date) : new Date();
    const isoDay = d.toISOString().slice(0, 10); // YYYY-MM-DD

    // un poids par jour → on upsert (update si existe)
    let entry = await repo.findOne({
      where: { user: { id: userId }, date: isoDay },
    });

    if (!entry) {
      entry = repo.create({
        user,
        date: isoDay,
        weightKg,
      });
    } else {
      entry.weightKg = weightKg;
    }

    const saved = await repo.save(entry);
    res.status(201).json(saved);
  } catch (e) {
    console.error('addMyWeight error', e);
    res.status(500).json({ error: e.message || String(e) });
  }
}

async function listForUser(req, res) {
  try {
    const { userId } = req.params;
    const repo = AppDataSource.getRepository(WeightEntry);
    const data = await repo.find({
      where: { user: { id: userId } },
      order: { date: 'ASC' },
    });
    res.json({ data });
  } catch (e) {
    console.error('listForUser weights error', e);
    res.status(500).json({ error: e.message || String(e) });
  }
}

module.exports = { listMyWeights, addMyWeight, listForUser };
