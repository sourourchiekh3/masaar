// src/controllers/adminUsers.controller.js
const { AppDataSource } = require('../config/data-source');
const User = require('../entities/User');
const Subscription = require('../entities/Subscription');
const Profile = require('../entities/Profile'); // ⬅️ ajoute ça

async function listWithSubStatus(_req, res) {
  const userRepo = AppDataSource.getRepository(User);
  const subRepo = AppDataSource.getRepository(Subscription);

  const users = await userRepo.find({
    where: { role: 'client' },
    order: { createdAt: 'DESC' },
  });  const now = new Date();
  const rows = [];

  for (const u of users) {
    const sub = await subRepo.findOne({
      where: { user: { id: u.id } },
      order: { createdAt: 'DESC' },
    });

    let subStatus = 'none';
    let daysLeft = 0;

    if (sub) {
      subStatus = sub.status || 'unpaid';
      if (sub.startAt && sub.endAt) {
        const end = new Date(sub.endAt);
        const diffMs = end - now;
        daysLeft = Math.max(
          0,
          Math.ceil(diffMs / (1000 * 60 * 60 * 24)),
        );
        if (diffMs <= 0 && subStatus === 'active') {
          subStatus = 'expired';
        }
      }
    }

    rows.push({
      id: u.id,
      fullName: u.fullName,
      email: u.email,
      role: u.role,
      sub_status: subStatus,
      days_left: daysLeft,
    });
  }

  res.json({ data: rows });
}

// 🔽🔽🔽 NOUVELLE FONCTION
async function getUserDetails(req, res) {
  const userId = req.params.userId;

  const userRepo = AppDataSource.getRepository(User);
  const subRepo = AppDataSource.getRepository(Subscription);
  const profileRepo = AppDataSource.getRepository(Profile);

  const u = await userRepo.findOne({ where: { id: userId } });
  if (!u) {
    return res.status(404).json({ error: 'User not found' });
  }

  const now = new Date();
  const sub = await subRepo.findOne({
    where: { user: { id: userId } },
    order: { createdAt: 'DESC' },
  });

  let subStatus = 'none';
  let daysLeft = 0;

  if (sub) {
    subStatus = sub.status || 'unpaid';
    if (sub.startAt && sub.endAt) {
      const end = new Date(sub.endAt);
      const diffMs = end - now;
      daysLeft = Math.max(
        0,
        Math.ceil(diffMs / (1000 * 60 * 60 * 24)),
      );
      if (diffMs <= 0 && subStatus === 'active') {
        subStatus = 'expired';
      }
    }
  }

  let profile = await profileRepo.findOne({
    where: { user: { id: userId } },
  });

  // si le profil n’existe pas encore
  if (!profile) {
    profile = null;
  }

  return res.json({
    user: {
      id: u.id,
      fullName: u.fullName,
      email: u.email,
      role: u.role,
    },
    subscription: {
      status: subStatus,
      daysLeft,
    },
    profile, // contient weightKg, heightCm, weeklyGoal, gender, fitnessLevel, activityLevel, answers, etc.
  });
}

module.exports = { listWithSubStatus, getUserDetails };
