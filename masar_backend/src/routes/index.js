// src/routes/index.js
const { Router } = require('express');
const { sendMail } = require('../lib/mailer');

const Auth = require('../controllers/auth.controller');
const Plan = require('../controllers/plan.controller');
const Sub = require('../controllers/subscription.controller');
const Pay = require('../controllers/payment.controller');
const ProfileCtrl = require('../controllers/profile.controller');
const ClientPlanCtrl = require('../controllers/client_plan.controller');
const AdminCatalog = require('../controllers/adminCatalog.controller');
const CoachPlansCtrl = require('../controllers/coachPlan.controller');
const AdminUsersCtrl = require('../controllers/adminUsers.controller');
const InvitesCtrl = require('../controllers/invite.controller');
const Dashboard = require('../controllers/dashboard.controller');
const uploadVideoRoutes = require('./uploadVideo.routes');

// ↓ nouveaux controllers pour le dashboard client
const WeightCtrl = require('../controllers/weight.controller');        // à créer
const WorkoutLogCtrl = require('../controllers/workout_log.controller'); // à créer

const { requireRole } = require('../middlewares/roles');
const { authMiddleware } = require('../middlewares/auth');

const { upload } = require('../lib/upload');
const { translateText } = require('../lib/translate.service');
const {
  upsertMyPushToken,
  deleteMyPushToken,
} = require('../controllers/notifications.controller');
const { upsertMyFcmToken } = require('../controllers/deviceToken.controller');

const router = Router();

// ---- Health
router.get('/health', (req, res) => res.json({ ok: true, ts: Date.now() }));

// ---- DEBUG MAIL (GET /api/_debug/mail?to=xxx@y.com)
router.get('/_debug/mail', async (req, res) => {
  try {
    const to = String(req.query.to || '').trim();
    if (!to.includes('@')) return res.status(400).json({ error: 'Param "to" requis' });
    const info = await sendMail({
      to,
      subject: 'Test SMTP — Masaar',
      html: '<div style="font-family:sans-serif">✅ SMTP OK — <b>Masaar</b></div>',
      text: 'SMTP OK — Masaar',
    });
    return res.json({ ok: true, messageId: info.messageId });
  } catch (e) {
    return res.status(500).json({ ok: false, error: e.message || String(e) });
  }
});

// ---- Auth
router.post('/auth/login', Auth.loginPassword);
router.post('/auth/otp/request', Auth.otpRequest);
router.post('/auth/otp/verify', Auth.otpVerify);

// ---- Plans (public/client) = plans d’abonnement (paiement)
router.get('/plans', Plan.list);

// ---- Subscriptions
router.post('/subscriptions', authMiddleware, Sub.createForPlan);
router.get('/subscriptions/my', authMiddleware, Sub.mySubscriptions);

// ---- Payments (réel PayTabs)
router.post('/payments/checkout', authMiddleware, Pay.checkoutPaytabs);
router.post('/payments/paytabs/webhook', Pay.paytabsWebhook);
router.all('/payments/paytabs/return', Pay.paytabsReturn);

// ---- Profile (client)
router.get('/me/profile', authMiddleware, ProfileCtrl.getMe);
router.patch('/me/profile', authMiddleware, ProfileCtrl.patchMe);
router.post('/me/onboarding/answers', authMiddleware, ProfileCtrl.saveAnswers);
router.post('/me/paywall-choice', authMiddleware, ProfileCtrl.savePaywallChoice);

// ---- Dashboard client (vue globale)
router.get('/me/dashboard', authMiddleware, Dashboard.getDashboard);

// ========= NOUVELLES ROUTES DASHBOARD CLIENT =========

// Poids (courbe d’évolution)
router.get('/me/weights', authMiddleware, WeightCtrl.listMyWeights);
router.post('/me/weights', authMiddleware, WeightCtrl.addMyWeight);

router.get(
  '/admin/users/:userId/weights',
  authMiddleware,
  requireRole(['admin', 'coach']),
  WeightCtrl.listForUser,
);

// Logs de workouts (exos complétés + durée)
router.get('/me/workout-logs', authMiddleware, WorkoutLogCtrl.myLogs);
router.post(
  '/me/workouts/:workoutId/log',
  authMiddleware,
  WorkoutLogCtrl.logWorkout,
);

router.get(
  '/admin/users/:userId/workout-logs',
  authMiddleware,
  requireRole(['admin', 'coach']),
  WorkoutLogCtrl.logsForUser,
);

// ========= CLIENT PLANS (programme personnalisé) =========

// côté app client (ce que le client voit / suit)
router.get('/me/client-plans', authMiddleware, ClientPlanCtrl.myClientPlans);

// côté admin/coach (assigner & gérer les plans client)
router.get(
  '/admin/users/:userId/client-plans',
  authMiddleware,
  requireRole(['admin', 'coach']),
  ClientPlanCtrl.listForUser,
);

router.post(
  '/admin/users/:userId/client-plans',
  authMiddleware,
  requireRole(['admin', 'coach']),
  ClientPlanCtrl.createForUser,
);

router.patch(
  '/admin/client-plans/:planId',
  authMiddleware,
  requireRole(['admin', 'coach']),
  ClientPlanCtrl.updateClientPlan,
);

router.delete(
  '/admin/client-plans/:planId',
  authMiddleware,
  requireRole(['admin', 'coach']),
  ClientPlanCtrl.removeClientPlan,
);

// ========= Catalog admin (meals / workouts) =========
router.get(
  '/admin/meals',
  authMiddleware,
  requireRole(['admin', 'coach']),
  AdminCatalog.listMeals,
);
router.post(
  '/admin/meals',
  authMiddleware,
  requireRole(['admin', 'coach']),
  AdminCatalog.upsertMeal,
);
router.delete(
  '/admin/meals/:id',
  authMiddleware,
  requireRole(['admin', 'coach']),
  AdminCatalog.deleteMeal,
);

router.get(
  '/admin/workouts',
  authMiddleware,
  requireRole(['admin', 'coach']),
  AdminCatalog.listWorkouts,
);
router.post(
  '/admin/workouts',
  authMiddleware,
  requireRole(['admin', 'coach']),
  AdminCatalog.upsertWorkout,
);
router.delete(
  '/admin/workouts/:id',
  authMiddleware,
  requireRole(['admin', 'coach']),
  AdminCatalog.deleteWorkout,
);

// ========= Coach plans (programmes génériques du coach) =========
router.get(
  '/admin/coach-plans',
  authMiddleware,
  requireRole(['admin', 'coach']),
  CoachPlansCtrl.listPlans,
);
router.post(
  '/admin/coach-plans',
  authMiddleware,
  requireRole(['admin', 'coach']),
  CoachPlansCtrl.upsertPlan,
);
router.get(
  '/admin/coach-plans/:id/day/:dayIndex',
  authMiddleware,
  requireRole(['admin', 'coach']),
  CoachPlansCtrl.getDayItems,
);
router.post(
  '/admin/coach-plans/:id/day/:dayIndex/items',
  authMiddleware,
  requireRole(['admin', 'coach']),
  CoachPlansCtrl.addItem,
);
router.delete(
  '/admin/coach-plan-items/:itemId',
  authMiddleware,
  requireRole(['admin', 'coach']),
  CoachPlansCtrl.deleteItem,
);
router.post(
  '/admin/coach-plan-items/reorder',
  authMiddleware,
  requireRole(['admin', 'coach']),
  CoachPlansCtrl.reorderDay,
);

// ========= Users admin/coach (liste + détails) =========
router.get(
  '/admin/users/sub-status',
  authMiddleware,
  requireRole(['admin', 'coach']),
  AdminUsersCtrl.listWithSubStatus,
);

router.get(
  '/admin/users/:userId/details',
  authMiddleware,
  requireRole(['admin', 'coach']),
  AdminUsersCtrl.getUserDetails,
);

// ========= Upload (images meals / workouts) =========
router.post(
  '/admin/upload/:prefix',
  authMiddleware,
  requireRole(['admin', 'coach']),
  upload.single('file'),
  (req, res) => {
    if (!req.file) return res.status(400).json({ error: 'file required' });
    const baseUrl = `${req.protocol}://${req.get('host')}`;
    const url = `${baseUrl}/uploads/${req.file.filename}`;
    res.json({ url });
  },
);

// ========= Invites admin =========
router.get(
  '/admin/invites',
  authMiddleware,
  requireRole(['admin']),
  InvitesCtrl.listInvites,
);
router.post(
  '/admin/invites',
  authMiddleware,
  requireRole(['admin']),
  InvitesCtrl.createInvite,
);

// ========= Translate API (optionnel) =========
router.post('/translate', async (req, res) => {
  try {
    const { text, from, to } = req.body || {};
    if (!text) return res.status(400).json({ error: 'text required' });

    const translated = await translateText({
      text,
      from: from || 'en',
      to: to || 'ar',
    });

    res.json({ text, translated });
  } catch (e) {
    console.error('translate error', e);
    res.status(500).json({ error: e.message || String(e) });
  }
});

// ========= Push tokens (notifications) =========
router.post('/me/push-tokens', authMiddleware, upsertMyPushToken);
router.delete('/me/push-tokens', authMiddleware, deleteMyPushToken);

// ========= FCM token =========
router.post('/me/fcm-token', authMiddleware, upsertMyFcmToken);

// côté app client
router.get('/me/client-plans', authMiddleware, ClientPlanCtrl.myClientPlans);
router.get('/me/workout-plan', authMiddleware, ClientPlanCtrl.myWorkoutPlan);
router.get('/me/diet-plan', authMiddleware, ClientPlanCtrl.myDietPlan);

router.use(uploadVideoRoutes);

module.exports = router;
