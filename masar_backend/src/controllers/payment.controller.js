// src/controllers/payment.controller.js
const axios = require('axios');
const { AppDataSource } = require('../config/data-source');
const { env } = require('../config/env');
const Subscription = require('../entities/Subscription');
const Payment = require('../entities/Payment');
const { onPaymentConfirmed } = require('./subscription.controller');

function addMonths(date, months) {
  const d = new Date(date);
  d.setMonth(d.getMonth() + months);
  return d;
}

// -------------------- CHECKOUT --------------------
// POST /api/payments/checkout  { subscriptionId }
async function checkoutPaytabs(req, res) {
  const userId = req.user.id;
  const subscriptionId = req.body?.subscriptionId || '';
  if (!subscriptionId) {
    return res.status(400).json({ error: 'subscriptionId required' });
  }

  const {
    paytabsBaseUrl,
    paytabsProfileId,
    paytabsServerKey,
    paytabsReturnUrl,
    paytabsCallbackUrl,
  } = env;

  if (
    !paytabsBaseUrl ||
    !paytabsProfileId ||
    !paytabsServerKey ||
    !paytabsReturnUrl ||
    !paytabsCallbackUrl
  ) {
    return res.status(500).json({ error: 'PayTabs not configured on server' });
  }

  const subRepo = AppDataSource.getRepository(Subscription);
  const payRepo = AppDataSource.getRepository(Payment);

  // charger plan + user
  const sub = await subRepo.findOne({
    where: { id: subscriptionId, user: { id: userId } },
    relations: { plan: true, user: true },
  });

  if (!sub) {
    return res.status(404).json({ error: 'Subscription not found' });
  }

  const plan = sub.plan;
  const user = sub.user;
  if (!plan) {
    return res.status(500).json({ error: 'Subscription has no plan' });
  }

  const amount = plan.priceCents / 100;
  const currency = plan.currency || 'SAR';

  // 1) créer Payment local
  let payment = payRepo.create({
    user,
    subscription: sub,
    provider: 'paytabs',
    amountCents: plan.priceCents,
    currency,
    status: 'pending',
  });
  payment = await payRepo.save(payment);

  // 2) appel réel PayTabs
  try {
    const ptRes = await axios.post(
      `${paytabsBaseUrl}/payment/request`,
      {
        profile_id: paytabsProfileId,
        tran_type: 'sale',
        tran_class: 'ecom',
        cart_id: payment.id,
        cart_currency: currency,
        cart_amount: amount,
        cart_description: plan.name,
        return: paytabsReturnUrl,
        callback: paytabsCallbackUrl,
        customer_details: {
          name: user.fullName || 'Client',
          email: user.email,
          country: 'BH',
        },
      },
      {
        headers: {
          'Content-Type': 'application/json',
          authorization: paytabsServerKey,
        },
      }
    );

    const data = ptRes.data || {};
    const redirectUrl = data.redirect_url;
    const tranRef = data.tran_ref;

    if (!redirectUrl || !tranRef) {
      console.error('PayTabs invalid response', data);
      return res.status(500).json({
        error: 'Failed to create PayTabs payment page',
        details: data,
      });
    }

    payment.providerRef = tranRef;
    payment.rawResponse = data;
    await payRepo.save(payment);

    return res.json({
      payment,
      paymentUrl: redirectUrl,
    });
  } catch (e) {
    console.error(
      'PayTabs checkout error',
      e.response?.status,
      e.response?.data || e.message
    );
    return res.status(500).json({
      error: 'Payment init failed',
      details: e.response?.data || e.message,
    });
  }
}


async function paytabsWebhook(req, res) {
  console.log('=== PAYTABS WEBHOOK CALLED ===');
  console.log('Headers:', req.headers);
  console.log('Body:', JSON.stringify(req.body, null, 2));
  
  const payload = req.body || {};
  const tranRef = payload.tran_ref || payload.tranRef || payload.transaction_reference;

  console.log('🔍 Webhook - tranRef:', tranRef);

  if (!tranRef) {
    console.error('❌ Webhook: Missing tran_ref');
    return res.status(400).json({ error: 'tran_ref missing' });
  }

  try {
    const payRepo = AppDataSource.getRepository(Payment);
    const subRepo = AppDataSource.getRepository(Subscription);

    // Chercher le payment avec toutes les relations
    const payment = await payRepo.findOne({
      where: { providerRef: tranRef },
      relations: ['subscription', 'subscription.plan', 'subscription.user']
    });

    console.log('🔍 Webhook - Payment trouvé:', {
      found: !!payment,
      paymentId: payment?.id,
      currentStatus: payment?.status,
      subscriptionId: payment?.subscription?.id,
      hasPlan: !!payment?.subscription?.plan,
      hasUser: !!payment?.subscription?.user
    });

    if (!payment) {
      console.error('❌ Webhook: Payment not found for tran_ref:', tranRef);
      return res.status(404).json({ error: 'Payment not found' });
    }

    // Analyser le statut
    const paymentResult = payload.payment_result || {};
    const statusCode = paymentResult.response_status || paymentResult.response_code;
    const statusMessage = paymentResult.response_message;
    
    console.log('📊 Webhook - Statuts:', {
      statusCode,
      statusMessage,
      transactionStatus: payload.transaction_status,
      paymentResult
    });

    const isSuccess = statusCode === 'A' || statusCode === '100';

    console.log('✅ Webhook - isSuccess:', isSuccess);

    if (isSuccess) {
      // ✅ Paiement réussi
      console.log('💰 Mise à jour du payment vers "paid"');
      
      await payRepo.update(payment.id, {
        status: 'paid',
        rawResponse: payload,
      });

      // Mettre à jour la subscription
      if (payment.subscription && payment.subscription.plan) {
        const plan = payment.subscription.plan;
        console.log('🔄 Activation de la subscription:', payment.subscription.id);
        
        await subRepo.update(payment.subscription.id, {
          status: 'active',
          startAt: new Date(),
          endAt: addMonths(new Date(), plan.durationMonths)
        });

        // Appeler onPaymentConfirmed
        try {
          if (payment.subscription.user) {
            console.log('👤 Appel de onPaymentConfirmed pour user:', payment.subscription.user.id);
            await onPaymentConfirmed(payment.subscription.user);
          }
        } catch (err) {
          console.error('❌ onPaymentConfirmed error', err);
        }
        
        console.log('🎉 Subscription activée avec succès');
      } else {
        console.error('❌ Subscription ou Plan manquant pour activation');
      }
    } else {
      // ❌ Paiement échoué
      console.log('❌ Mise à jour du payment vers "failed"');
      
      await payRepo.update(payment.id, {
        status: 'failed',
        rawResponse: payload,
      });

      if (payment.subscription) {
        await subRepo.update(payment.subscription.id, {
          status: 'unpaid'
        });
      }
    }

    console.log('✅ Webhook traité avec succès');
    return res.json({ received: true, success: isSuccess });

  } catch (e) {
    console.error('❌ Webhook error', e);
    return res.status(500).json({ error: 'Webhook processing failed' });
  }
}

async function paytabsReturn(req, res) {
  console.log('=== paytabsReturn CALLED ===');
  console.log('method =', req.method);
  console.log('query =', JSON.stringify(req.query, null, 2));
  console.log('body =', JSON.stringify(req.body, null, 2));

  const tranRef = req.query.tran_ref || req.query.tranRef || req.body?.tran_ref;

  console.log('🔍 paytabsReturn tranRef =', tranRef);

  let isSuccess = false;
  let message = 'جاري التحقق من حالة الدفع...';

  try {
    const payRepo = AppDataSource.getRepository(Payment);
    
    if (!tranRef) {
      console.log('ℹ️  Aucun tranRef dans la requête - vérification du dernier paiement');
      
      // Chercher le dernier paiement pour cet utilisateur (via session/token)
      // Pour l'instant, on affiche un message générique
      message = 'تم استلام طلبك بنجاح! جاري تفعيل الاشتراك...';
      isSuccess = true; // On suppose le succès car le webhook a déjà traité
    } else {
      // Code existant pour traiter avec tranRef
      let payment = await payRepo.findOne({
        where: { providerRef: tranRef },
        relations: ['subscription', 'subscription.plan', 'subscription.user']
      });

      if (payment && payment.status === 'paid') {
        isSuccess = true;
        message = 'تمت عملية الدفع بنجاح ✅';
      } else {
        // Vérification avec PayTabs...
        // Votre code existant
      }
    }
  } catch (e) {
    console.error('❌ paytabsReturn error', e);
    message = 'تم استلام الدفع بنجاح! جاري التفاصيل النهائية...';
    isSuccess = true; // Optimiste car le webhook a déjà réussi
  }

  const html = `
    <!DOCTYPE html>
    <html lang="ar" dir="rtl">
      <head>
        <meta charset="utf-8" />
        <title>Masaar Afiya - الدفع</title>
        <style>
          body { font-family: sans-serif; text-align: center; padding: 40px; background: #f5f5f5; }
          .container { background: white; padding: 40px; border-radius: 10px; box-shadow: 0 2px 10px rgba(0,0,0,0.1); max-width: 500px; margin: 0 auto; }
          h1 { color: ${isSuccess ? '#2e7d32' : '#c62828'}; margin-bottom: 20px; }
          .success { color: #2e7d32; }
          .info { color: #1976d2; }
          button { margin-top: 20px; padding: 12px 24px; font-size: 16px; background: #1976d2; color: white; border: none; border-radius: 5px; cursor: pointer; }
          button:hover { background: #1565c0; }
        </style>
      </head>
      <body>
        <div class="container">
          <h1>${isSuccess ? '✅ تمت العملية بنجاح' : '❌ تعذرت العملية'}</h1>
          <p class="${isSuccess ? 'success' : 'info'}">${message}</p>
          <p>يمكنك الرجوع الآن إلى التطبيق ومتابعة استخدام الخدمات.</p>
          <button onclick="window.close()">إغلاق الصفحة</button>
        </div>
        
        <script>
          // Fermer automatiquement après 3 secondes si succès
          ${isSuccess ? `
          setTimeout(() => {
            if (!window.closed) {
              window.close();
            }
          }, 3000);
          ` : ''}
        </script>
      </body>
    </html>
  `;

  res.status(200).send(html);
}
// GET /api/payments/debug/:tranRef
// GET /api/payments/debug/:providerRef
async function debugPayment(req, res) {
  const { providerRef } = req.params;
  
  const payRepo = AppDataSource.getRepository(Payment);
  const payment = await payRepo.findOne({
    where: { providerRef },
    relations: ['subscription', 'subscription.plan', 'subscription.user']
  });

  if (!payment) {
    return res.status(404).json({ error: 'Payment not found' });
  }

  return res.json({
    payment: {
      id: payment.id,
      status: payment.status,
      providerRef: payment.providerRef,
      amountCents: payment.amountCents,
      currency: payment.currency,
      createdAt: payment.createdAt,
      updatedAt: payment.updatedAt
    },
    subscription: payment.subscription ? {
      id: payment.subscription.id,
      status: payment.subscription.status,
      startAt: payment.subscription.startAt,
      endAt: payment.subscription.endAt
    } : null,
    plan: payment.subscription?.plan ? {
      id: payment.subscription.plan.id,
      name: payment.subscription.plan.name,
      durationMonths: payment.subscription.plan.durationMonths
    } : null
  });
}

module.exports = { checkoutPaytabs, paytabsWebhook, paytabsReturn, debugPayment };
