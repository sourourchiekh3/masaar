const { AppDataSource } = require('../config/data-source');
const CoachPlan = require('../entities/CoachPlan');
const CoachPlanItem = require('../entities/CoachPlanItem');

function ensureCoachOrAdmin(req, res) {
  if (!req.user || !['admin', 'coach'].includes(req.user.role)) {
    res.status(403).json({ error: 'forbidden' });
    return false;
  }
  return true;
}

// GET /api/admin/coach-plans
async function listPlans(req, res) {
  if (!ensureCoachOrAdmin(req, res)) return;
  const repo = AppDataSource.getRepository(CoachPlan);
  const data = await repo.find({ order: { id: 'DESC' } });
  res.json({ data });
}

// POST /api/admin/coach-plans   { id?, title, goal, days }
async function upsertPlan(req, res) {
  if (!ensureCoachOrAdmin(req, res)) return;

  const { id, title, goal, days } = req.body || {};
  if (!title) return res.status(400).json({ error: 'title required' });

  const repo = AppDataSource.getRepository(CoachPlan);
  let plan;

  if (id) {
    plan = await repo.findOneBy({ id });
    if (!plan) return res.status(404).json({ error: 'Plan not found' });
  } else {
    plan = repo.create();
  }

  plan.title = title;
  plan.goal  = goal ?? null;
  plan.days  = days ?? 7;

  const saved = await repo.save(plan);
  res.json({ data: saved });
}

// GET /api/admin/coach-plans/:id/day/:dayIndex
async function getDayItems(req, res) {
  if (!ensureCoachOrAdmin(req, res)) return;

  const plan_id   = Number(req.params.id);
  const day_index = Number(req.params.dayIndex ?? req.query.dayIndex ?? 0);

  if (!plan_id && plan_id !== 0) {
    return res.status(400).json({ error: 'plan id required' });
  }

  const repo = AppDataSource.getRepository(CoachPlanItem);
  const data = await repo.find({
    where: { plan_id, day_index },
    order: { order_index: 'ASC' },
  });

  res.json({ data });
}

// POST /api/admin/coach-plans/:id/day/:dayIndex/items
// body: { type, ref_id, order_index? }
async function addItem(req, res) {
  if (!ensureCoachOrAdmin(req, res)) return;

  const plan_id   = Number(req.params.id);
  const day_index = Number(req.params.dayIndex ?? req.body.day_index ?? 0);
  const { type, ref_id, order_index } = req.body || {};

  if (!plan_id && plan_id !== 0) {
    return res.status(400).json({ error: 'plan id required' });
  }
  if (!['meal', 'workout'].includes(type)) {
    return res.status(400).json({ error: 'type must be meal or workout' });
  }
  if (!ref_id) {
    return res.status(400).json({ error: 'ref_id required' });
  }

  const repo = AppDataSource.getRepository(CoachPlanItem);
  const item = repo.create({
    plan_id,
    day_index,
    type,
    ref_id,
    order_index: order_index ?? 0,
  });
  const saved = await repo.save(item);
  res.json({ data: saved });
}

// DELETE /api/admin/coach-plan-items/:itemId
async function deleteItem(req, res) {
  if (!ensureCoachOrAdmin(req, res)) return;

  const id = Number(req.params.itemId);
  if (!id) return res.status(400).json({ error: 'id required' });

  await AppDataSource.getRepository(CoachPlanItem).delete({ id });
  res.json({ ok: true });
}

// POST /api/admin/coach-plan-items/reorder
// body: { plan_id, day_index, ids: [..] }
async function reorderDay(req, res) {
  if (!ensureCoachOrAdmin(req, res)) return;

  const { plan_id, day_index, ids } = req.body || {};
  if (!plan_id && plan_id !== 0) return res.status(400).json({ error: 'plan_id required' });
  if (typeof day_index !== 'number') return res.status(400).json({ error: 'day_index required' });
  if (!Array.isArray(ids)) return res.status(400).json({ error: 'ids array required' });

  const repo = AppDataSource.getRepository(CoachPlanItem);

  for (let i = 0; i < ids.length; i += 1) {
    await repo.update(
      { id: ids[i], plan_id, day_index },
      { order_index: i },
    );
  }

  res.json({ ok: true });
}

module.exports = {
  listPlans,
  upsertPlan,
  getDayItems,
  addItem,
  deleteItem,
  reorderDay,
};
