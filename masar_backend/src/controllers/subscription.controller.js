const { AppDataSource } = require('../config/data-source');
const SubscriptionPlan = require('../entities/SubscriptionPlan');
const User = require('../entities/User');
const Subscription = require('../entities/Subscription');
const { createSubscription } = require('../services/subscription.service');
const { sendToUserIds } = require('../services/notifications.service');

async function createForPlan(req, res) {
  const userId = req.user.id;
  const planId = req.body?.planId || '';
  if (!planId) return res.status(400).json({ error: 'planId required' });

  const planRepo = AppDataSource.getRepository(SubscriptionPlan);
  const plan = await planRepo.findOne({ where: { id: planId, isActive: true } });
  if (!plan) return res.status(404).json({ error: 'Plan not found' });

  const user = await AppDataSource.getRepository(User).findOneBy({ id: userId });
  const sub = await createSubscription(user, plan);
  return res.status(201).json({ subscription: sub });
}

async function mySubscriptions(req, res) {
  const userId = req.user.id;
  const subs = await AppDataSource.getRepository(Subscription).find({
    where: { user: { id: userId } },
    order: { createdAt: 'DESC' }
  });
  return res.json({ data: subs });
}
async function onPaymentConfirmed(user) {
  // Tous les coachs (ou les admins)
  const userRepo = AppDataSource.getRepository(User);
  const coaches = await userRepo.find({ where: { role: 'coach' } }); // ou ['coach', 'admin']
  const coachIds = coaches.map(c => c.id);

  await sendToUserIds(coachIds, {
    title: 'New paid client',
    body: `${user.fullName || user.email} just paid and is waiting for a plan.`,
    data: {
      type: 'new_payment',
      userId: user.id,
    },
  });
}
module.exports = { createForPlan, mySubscriptions,onPaymentConfirmed, };
