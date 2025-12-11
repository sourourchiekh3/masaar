// src/controllers/client_plan.controller.js
const { AppDataSource } = require('../config/data-source');
const { In } = require('typeorm');

const ClientPlan = require('../entities/ClientPlan');
const User = require('../entities/User');
const CoachPlan = require('../entities/CoachPlan');
const CoachPlanItem = require('../entities/CoachPlanItem');
const Workout = require('../entities/Workout');
const Meal = require('../entities/Meal');
const { sendToUserIds } = require('../services/notifications.service');

// -------- helpers communs --------

async function _findLatestClientPlan(userId) {
  const repo = AppDataSource.getRepository(ClientPlan);
  // on prend le dernier plan (diet+workout sont dans le même CoachPlan)
  return repo.findOne({
    where: { user: { id: userId } },
    order: { startAt: 'DESC' },
    relations: { coachPlan: true, coach: true },
  });
}

function _computeDayIndex(startAt, coachPlanDays) {
  const start = new Date(startAt || new Date());
  const today = new Date();

  const diffDays = Math.floor(
    (today.setHours(0, 0, 0, 0) - start.setHours(0, 0, 0, 0)) /
      (1000 * 60 * 60 * 24),
  );

  let dayIndex = diffDays;
  if (dayIndex < 0) dayIndex = 0;
  if (typeof coachPlanDays === 'number' && coachPlanDays > 0) {
    if (dayIndex >= coachPlanDays) dayIndex = coachPlanDays - 1;
  }
  return dayIndex;
}

function _planHeader(cp, coachPlan, dayIndex) {
  return {
    clientPlanId: cp.id,
    type: cp.type,
    startAt: cp.startAt,
    dayIndex,
    dayNumber: dayIndex + 1,
    title: coachPlan.title,
    coachName:
      (cp.coach && (cp.coach.fullName || cp.coach.email)) || null,
  };
}

// -------- API côté client --------

// GET /me/client-plans
async function myClientPlans(req, res) {
  const repo = AppDataSource.getRepository(ClientPlan);
  const plans = await repo.find({
    where: { user: { id: req.user.id } },
    order: { createdAt: 'DESC' },
  });
  res.json({ data: plans });
}

// GET /me/workout-plan  → items type "workout"
async function myWorkoutPlan(req, res) {
  const userId = req.user.id;
  const cp = await _findLatestClientPlan(userId);

  if (!cp || !cp.coachPlan) {
    return res.json({ plan: null, items: [] });
  }

  const coachPlan = cp.coachPlan;
  const dayIndex = _computeDayIndex(cp.startAt, coachPlan.days);

  const itemRepo = AppDataSource.getRepository(CoachPlanItem);
  const items = await itemRepo.find({
    where: { plan_id: coachPlan.id, day_index: dayIndex, type: 'workout' },
    order: { order_index: 'ASC' },
  });

  if (!items.length) {
    return res.json({
      plan: _planHeader(cp, coachPlan, dayIndex),
      items: [],
    });
  }

  const workoutIds = [
    ...new Set(items.map((it) => Number(it.ref_id)).filter(Boolean)),
  ];
  const workoutRepo = AppDataSource.getRepository(Workout);
  const workouts = workoutIds.length
    ? await workoutRepo.findBy({ id: In(workoutIds) })
    : [];

  const workoutMap = {};
  for (const w of workouts) workoutMap[w.id] = w;

 const outItems = items.map((it) => {
  const w = workoutMap[it.ref_id] || {};
  const durationMin = w.duration_min || 0;
  return {
    id: it.id,
    workoutId: it.ref_id,
    title: w.title || `Workout #${it.ref_id}`,
    imageUrl: w.image_url || null,
    durationSec: durationMin > 0 ? durationMin * 60 : 30,
    videoUrl: w.video_url || null,   // 👈 NEW
  };
});

  return res.json({
    plan: _planHeader(cp, coachPlan, dayIndex),
    items: outItems,
  });
}

// GET /me/diet-plan  → items type "meal"
async function myDietPlan(req, res) {
  const userId = req.user.id;
  const cp = await _findLatestClientPlan(userId);

  if (!cp || !cp.coachPlan) {
    return res.json({ plan: null, items: [] });
  }

  const coachPlan = cp.coachPlan;
  const dayIndex = _computeDayIndex(cp.startAt, coachPlan.days);

  const itemRepo = AppDataSource.getRepository(CoachPlanItem);
  const items = await itemRepo.find({
    where: { plan_id: coachPlan.id, day_index: dayIndex, type: 'meal' },
    order: { order_index: 'ASC' },
  });

  if (!items.length) {
    return res.json({
      plan: _planHeader(cp, coachPlan, dayIndex),
      items: [],
    });
  }

  const mealIds = [
    ...new Set(items.map((it) => Number(it.ref_id)).filter(Boolean)),
  ];
  const mealRepo = AppDataSource.getRepository(Meal);
  const meals = mealIds.length
    ? await mealRepo.findBy({ id: In(mealIds) })
    : [];

  const mealMap = {};
  for (const m of meals) mealMap[m.id] = m;

  const outItems = items.map((it) => {
    const m = mealMap[it.ref_id] || {};
    return {
      id: it.id,
      mealId: it.ref_id,
      title: m.title || `Meal #${it.ref_id}`,
      imageUrl: m.image_url || null,
      calories: m.calories,
      protein: m.protein,
      carbs: m.carbs,
      fat: m.fat,
    };
  });

  return res.json({
    plan: _planHeader(cp, coachPlan, dayIndex),
    items: outItems,
  });
}

// -------- API côté coach/admin --------

// GET /admin/users/:userId/client-plans
async function listForUser(req, res) {
  const { userId } = req.params;
  const repo = AppDataSource.getRepository(ClientPlan);
  const plans = await repo.find({
    where: { user: { id: userId } },
    order: { createdAt: 'DESC' },
  });
  res.json({ data: plans });
}

// POST /admin/users/:userId/client-plans
async function createForUser(req, res) {
  const { userId } = req.params;
  let { planId, startAt, type } = req.body || {};

  if (!type) type = 'workout'; // valeur par défaut pour compatibilité

  if (!['diet', 'workout'].includes(type)) {
    return res.status(400).json({ error: 'type must be diet|workout' });
  }
  if (!planId) return res.status(400).json({ error: 'planId required' });
  if (!startAt) return res.status(400).json({ error: 'startAt required' });

  const userRepo = AppDataSource.getRepository(User);
  const coachPlanRepo = AppDataSource.getRepository(CoachPlan);
  const clientRepo = AppDataSource.getRepository(ClientPlan);

  const user = await userRepo.findOneBy({ id: userId });
  if (!user) return res.status(404).json({ error: 'user not found' });

  const coachPlan = await coachPlanRepo.findOne({ where: { id: planId } });
  if (!coachPlan) {
    return res.status(404).json({ error: 'coach plan not found' });
  }

  let cp = clientRepo.create({
    type,
    user,
    coach: req.user || null,
    coachPlan,
    startAt: new Date(startAt),
  });

  cp = await clientRepo.save(cp);
  return res.status(201).json({ data: cp });
}

// PATCH /admin/client-plans/:planId
async function updateClientPlan(req, res) {
  const { planId } = req.params;
  const repo = AppDataSource.getRepository(ClientPlan);
  const plan = await repo.findOne({ where: { id: planId } });
  if (!plan) return res.status(404).json({ error: 'plan not found' });

  const { type, startAt } = req.body || {};

  if (type && !['diet', 'workout'].includes(type)) {
    return res.status(400).json({ error: 'invalid type' });
  }

  if (type !== undefined) plan.type = type;
  if (startAt !== undefined) plan.startAt = new Date(startAt);

  const saved = await repo.save(plan);
  res.json({ data: saved });
}

// DELETE /admin/client-plans/:planId
async function removeClientPlan(req, res) {
  const { planId } = req.params;
  const repo = AppDataSource.getRepository(ClientPlan);
  const plan = await repo.findOne({ where: { id: planId } });
  if (!plan) return res.status(404).json({ error: 'plan not found' });
  await repo.remove(plan);
  res.json({ ok: true });
}

// POST /me/client-plans/:planId/complete
async function markPlanCompleted(req, res) {
  const { planId } = req.params;
  const repo = AppDataSource.getRepository(ClientPlan);

  const cp = await repo.findOne({
    where: { id: planId, user: { id: req.user.id } },
    relations: ['coach', 'user', 'coachPlan'],
  });
  if (!cp) return res.status(404).json({ error: 'plan not found' });

  cp.completedAt = new Date();
  await repo.save(cp);

  if (cp.coach) {
    await sendToUserIds([cp.coach.id], {
      title: 'Plan finished',
      body: `${cp.user.fullName || cp.user.email} finished plan "${cp.coachPlan.title}". Assign a new week.`,
      data: {
        type: 'plan_completed',
        userId: cp.user.id,
        clientPlanId: cp.id.toString(),
      },
    });
  }

  res.json({ data: cp });
}

module.exports = {
  myClientPlans,
  myWorkoutPlan,
  myDietPlan,
  listForUser,
  createForUser,
  updateClientPlan,
  removeClientPlan,
  markPlanCompleted,
};
