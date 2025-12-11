// src/controllers/profile.controller.js
const { AppDataSource } = require('../config/data-source');
const Profile = require('../entities/Profile');
const User = require('../entities/User');

function pickAllowed(body) {
  const allowed = [
    'lang','gender','fitnessLevel','activityLevel',
    'heightCm','weightKg','weeklyGoal',
    'onboardingDone','onboardingStep',
  ];
  const out = {};
  for (const k of allowed) if (body[k] !== undefined) out[k] = body[k];
  return out;
}

// GET /api/me/profile
async function getMe(req, res) {
  const userId = req.user.id;
  const repo = AppDataSource.getRepository(Profile);
  let p = await repo.findOne({ where: { user: { id: userId } } });
  if (!p) {
    const u = await AppDataSource.getRepository(User).findOne({ where: { id: userId } });
    p = repo.create({ user: u, lang: 'en', onboardingDone: false, onboardingStep: 0 });
    await repo.save(p);
  }
  res.json({ profile: p });
}

// PATCH /api/me/profile
async function patchMe(req, res) {
  const userId = req.user.id;
  const repo = AppDataSource.getRepository(Profile);
  let p = await repo.findOne({ where: { user: { id: userId } } });
  if (!p) {
    const u = await AppDataSource.getRepository(User).findOne({ where: { id: userId } });
    p = repo.create({ user: u });
  }
  Object.assign(p, pickAllowed(req.body || {}));
  await repo.save(p);
  res.json({ profile: p });
}

// POST /api/me/onboarding/answers  { answers: {...} }
// POST /api/me/onboarding/answers  { answers: {...} }
async function saveAnswers(req, res) {
  const userId = req.user.id;
  const repo = AppDataSource.getRepository(Profile);
  let p = await repo.findOne({ where: { user: { id: userId } } });
  if (!p) {
    const u = await AppDataSource.getRepository(User).findOne({ where: { id: userId } });
    p = repo.create({ user: u });
  }

  // الجديد الجاي من Flutter
  const patch = req.body?.answers || {};

  // القديم الموجود في الـ DB
  const current = p.answers || {};

  // MERGE: القديم + الجديد (الجديد يغلب لو نفس المفتاح)
  p.answers = { ...current, ...patch };

  await repo.save(p);
  return res.json({ ok: true, answers: p.answers });
}


// POST /api/me/paywall-choice  { choice: {...} }
async function savePaywallChoice(req, res) {
  const userId = req.user.id;
  const repo = AppDataSource.getRepository(Profile);
  let p = await repo.findOne({ where: { user: { id: userId } } });
  if (!p) {
    const u = await AppDataSource.getRepository(User).findOne({ where: { id: userId } });
    p = repo.create({ user: u });
  }
  const choice = req.body?.choice || {};
  const current = p.answers || {};
  p.answers = { ...current, paywall: choice };
  await repo.save(p);
  res.json({ ok: true });
}

module.exports = { getMe, patchMe, saveAnswers, savePaywallChoice };
