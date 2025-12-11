const { AppDataSource } = require('../config/data-source');
const Meal = require('../entities/Meal');
const Workout = require('../entities/Workout');

function ensureCoachOrAdmin(req, res) {
  if (!req.user || !['admin', 'coach'].includes(req.user.role)) {
    res.status(403).json({ error: 'forbidden' });
    return false;
  }
  return true;
}

// ---------- MEALS ----------

async function listMeals(req, res) {
  if (!ensureCoachOrAdmin(req, res)) return;
  const repo = AppDataSource.getRepository(Meal);
  const q = String(req.query.q || '').trim();
  const idsParam = String(req.query.ids || '').trim();

  let qb = repo.createQueryBuilder('m').orderBy('m.id', 'DESC');

  if (idsParam) {
    const ids = idsParam
      .split(',')
      .map((x) => parseInt(x, 10))
      .filter((x) => !Number.isNaN(x));
    if (ids.length) {
      qb = qb.where('m.id IN (:...ids)', { ids });
    }
  } else if (q) {
    qb = qb.where('LOWER(m.title) LIKE LOWER(:q)', { q: `%${q}%` });
  }

  const data = await qb.getMany();
  res.json({ data });
}


async function upsertMeal(req, res) {
  if (!ensureCoachOrAdmin(req, res)) return;

  const {
    id,
    title,
    description,
    calories,
    protein,
    carbs,
    fat,
    image_url,
  } = req.body || {};

  if (!title) return res.status(400).json({ error: 'title required' });

  const repo = AppDataSource.getRepository(Meal);
  let meal;

  if (id) {
    meal = await repo.findOneBy({ id });
    if (!meal) return res.status(404).json({ error: 'Meal not found' });
  } else {
    meal = repo.create();
  }

  meal.title       = title;
  meal.description = description ?? null;
  meal.calories    = calories ?? null;
  meal.protein     = protein ?? null;
  meal.carbs       = carbs ?? null;
  meal.fat         = fat ?? null;
  meal.image_url   = image_url ?? null;

  const saved = await repo.save(meal);
  res.json({ data: saved });
}

async function deleteMeal(req, res) {
  if (!ensureCoachOrAdmin(req, res)) return;
  const id = Number(req.params.id);
  if (!id) return res.status(400).json({ error: 'id required' });

  await AppDataSource.getRepository(Meal).delete({ id });
  res.json({ ok: true });
}

// ---------- WORKOUTS ----------

async function listWorkouts(req, res) {
  if (!ensureCoachOrAdmin(req, res)) return;
  const repo = AppDataSource.getRepository(Workout);
  const q = String(req.query.q || '').trim();
  const idsParam = String(req.query.ids || '').trim();

  let qb = repo.createQueryBuilder('w').orderBy('w.id', 'DESC');

  if (idsParam) {
    const ids = idsParam
      .split(',')
      .map((x) => parseInt(x, 10))
      .filter((x) => !Number.isNaN(x));
    if (ids.length) {
      qb = qb.where('w.id IN (:...ids)', { ids });
    }
  } else if (q) {
    qb = qb.where('LOWER(w.title) LIKE LOWER(:q)', { q: `%${q}%` });
  }

  const data = await qb.getMany();
  res.json({ data });
}


async function upsertWorkout(req, res) {
  if (!ensureCoachOrAdmin(req, res)) return;

  const {
    id,
    title,
    description,
    duration_min,
    level,
    video_url,
    image_url,
  } = req.body || {};

  if (!title) return res.status(400).json({ error: 'title required' });

  const repo = AppDataSource.getRepository(Workout);
  let w;

  if (id) {
    w = await repo.findOneBy({ id });
    if (!w) return res.status(404).json({ error: 'Workout not found' });
  } else {
    w = repo.create();
  }

  w.title        = title;
  w.description  = description ?? null;
  w.duration_min = duration_min ?? null;
  w.level        = level ?? null;
  w.video_url    = video_url ?? null;
  w.image_url    = image_url ?? null;

  const saved = await repo.save(w);
  res.json({ data: saved });
}

async function deleteWorkout(req, res) {
  if (!ensureCoachOrAdmin(req, res)) return;
  const id = Number(req.params.id);
  if (!id) return res.status(400).json({ error: 'id required' });

  await AppDataSource.getRepository(Workout).delete({ id });
  res.json({ ok: true });
}


module.exports = {
  listMeals,
  upsertMeal,
  deleteMeal,
  listWorkouts,
  upsertWorkout,
  deleteWorkout,
};
