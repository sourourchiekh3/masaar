// src/lib/mailer.js
const nodemailer = require('nodemailer');
const { env } = require('../config/env');

// نبني الـ transporter على حسب .env
const transporter = nodemailer.createTransport({
  host: env.smtp.host,
  port: env.smtp.port,
  secure: Number(env.smtp.port) === 465, // true مع 465 (SMTPS)
  auth: env.smtp.user
    ? { user: env.smtp.user, pass: env.smtp.pass }
    : undefined, // ينجم يمشي بلا auth لو SMTP يسمح
});

/**
 * تأكيد الإتصال بالـ SMTP (اختياري تناديها في startup)
 */
async function verifyTransport() {
  try {
    await transporter.verify();
    console.log('[Mailer] SMTP connection OK →', env.smtp.host + ':' + env.smtp.port);
  } catch (err) {
    console.error('[Mailer] SMTP verify failed:', err?.message || err);
  }
}

/**
 * إرسال بريد بسيط
 * @param {Object} p
 * @param {string} p.to           - المرسل إليه (email)
 * @param {string} p.subject      - العنوان
 * @param {string} [p.html]       - HTML body
 * @param {string} [p.text]       - نص بديل (اختياري)
 * @param {string} [p.from]       - عنوان from (يستعمل env.mail.from إذا مش ممرّر)
 */
async function sendMail({ to, subject, html, text, from }) {
  if (!to || !subject) {
    throw new Error('sendMail: "to" and "subject" are required');
  }
  return transporter.sendMail({
    from: from || env.mail.from,
    to,
    subject,
    html,
    text,
  });
}

module.exports = { transporter, sendMail, verifyTransport };
