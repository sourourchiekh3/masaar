const { AppDataSource } = require('../config/data-source');
const { env } = require('../config/env');
const User = require('../entities/User');
const OtpCode = require('../entities/OtpCode');
const { sendMail } = require('../lib/mailer');
const { otpEmailHtml, otpEmailText } = require('../templates/otpEmail');
const bcrypt = require('bcryptjs');
const crypto = require('crypto');
const jwt = require('jsonwebtoken');

// موجودين أصلاً (تأكد):
function signToken(payload) { return jwt.sign(payload, env.jwtSecret, { expiresIn: '30d' }); }
async function hashPassword(p) { const salt = await bcrypt.genSalt(10); return bcrypt.hash(p, salt); }
async function checkPassword(p, hash) { return bcrypt.compare(p, hash); }
async function findUserByEmail(email) {
  return AppDataSource.getRepository(User).findOne({ where: { email } });
}

function generate6() {
  return String(Math.floor(100000 + Math.random()*900000)); // 6-digit
}

async function requestOtp(email, purpose, minutes = 10) {
  const now = Date.now();
  const repo = AppDataSource.getRepository(OtpCode);

  // (اختياري) Rate-limit: إذا آخر واحد أقل من 45 ثانية، نُعيد نفس الكود
  const recent = await repo.findOne({
    where: { email, purpose, usedAt: null },
    order: { createdAt: 'DESC' },
  });
  if (recent && (now - new Date(recent.createdAt).getTime()) < 45*1000) {
    // أعد إرسال نفس الكود
    await sendMail({
      to: email,
      subject: `${env.app?.name || 'Masaar'} — OTP`,
      html: otpEmailHtml({ email, code: recent.code, purpose, minutes }),
      text: otpEmailText({ email, code: recent.code, purpose, minutes }),
    });
    const devCode = process.env.NODE_ENV === 'development' ? recent.code : null;
    return { ok: true, devCode };
  }

  // أنشئ كود جديد
  const code = generate6();
  const expiresAt = new Date(now + minutes*60*1000);
  const row = repo.create({ email, purpose, code, expiresAt, attempts: 0 });
  await repo.save(row);

  await sendMail({
    to: email,
    subject: `${env.app?.name || 'Masaar'} — OTP`,
    html: otpEmailHtml({ email, code, purpose, minutes }),
    text: otpEmailText({ email, code, purpose, minutes }),
  });

  const devCode = process.env.NODE_ENV === 'development' ? code : null;
  return { ok: true, devCode };
}

// LOGIN via OTP
// LOGIN via OTP
async function loginWithOtp({ email, code }) {
  await verifyOtpAndConsume({ email, purpose: 'login', code });

  const userRepo = AppDataSource.getRepository(User);
  const u = await userRepo.findOne({ where: { email } });
  if (!u) throw new Error('User not found');

  const token = signToken({ id: u.id, email: u.email, role: u.role });
  return { 
    token, 
    user: { 
      id: u.id, 
      email: u.email, 
      fullName: u.fullName, 
      role: u.role 
    } 
  };
}

async function verifyOtpAndConsume({ email, purpose, code }) {
  const repo = AppDataSource.getRepository(OtpCode);
  const row = await repo.findOne({
    where: { email, purpose, usedAt: null },
    order: { createdAt: 'DESC' },
  });
  if (!row) throw new Error('No active code');
  if (row.expiresAt.getTime() < Date.now()) throw new Error('Code expired');

  // حدّ المحاولات
  row.attempts = (row.attempts || 0) + 1;
  if (row.attempts > 5) { // قفل
    row.usedAt = new Date();
    await repo.save(row);
    throw new Error('Too many attempts');
  }

  if (row.code !== String(code).trim()) {
    await repo.save(row); // حفظ attempts
    throw new Error('Invalid code');
  }

  // نجّح واستهلك
  row.usedAt = new Date();
  await repo.save(row);
  return true;
}

// SIGNUP via OTP
async function signupWithOtp({ email, code, fullName = 'User', password }) {
  await verifyOtpAndConsume({ email, purpose: 'signup', code });

  const userRepo = AppDataSource.getRepository(User);
  let u = await userRepo.findOne({ where: { email } });

  if (!u) {
    const passwordHash = await hashPassword(password || crypto.randomBytes(12).toString('base64'));
    u = userRepo.create({ email, fullName, passwordHash, role: 'client' });
    await userRepo.save(u);
  } else if (fullName && !u.fullName) {
    u.fullName = fullName;
    await userRepo.save(u);
  }

  const token = signToken({ id: u.id, email: u.email, role: u.role });
  return { token, user: { id: u.id, email: u.email, fullName: u.fullName, role: u.role } };
}

// RESET via OTP
async function resetPasswordWithOtp({ email, code, newPassword }) {
  if (!newPassword || newPassword.length < 6) throw new Error('Weak password');
  await verifyOtpAndConsume({ email, purpose: 'reset', code });

  const userRepo = AppDataSource.getRepository(User);
  const u = await userRepo.findOne({ where: { email } });
  if (!u) throw new Error('User not found');

  u.passwordHash = await hashPassword(newPassword);
  await userRepo.save(u);
  return { ok: true };
}
// LOGIN with email + password (sans OTP)
async function loginWithPassword({ email, password }) {
  const userRepo = AppDataSource.getRepository(User);
  const u = await userRepo.findOne({ where: { email } });
  if (!u) throw new Error('Invalid credentials');

  const ok = await checkPassword(password, u.passwordHash);
  if (!ok) throw new Error('Invalid credentials');

  const token = signToken({ id: u.id, email: u.email, role: u.role });
  return {
    token,
    user: {
      id: u.id,
      email: u.email,
      fullName: u.fullName,
      role: u.role,
    },
  };
}


module.exports = {
  signToken, hashPassword, checkPassword, findUserByEmail,
  requestOtp, signupWithOtp, resetPasswordWithOtp, loginWithPassword, 
};
