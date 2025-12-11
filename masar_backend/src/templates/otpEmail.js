const { env } = require('../config/env');

function otpEmailHtml({ email, code, purpose, minutes = 10 }) {
  const appName = env.app?.name || 'Masaar';
  const purposeLabel = purpose === 'signup' ? 'Sign up' : (purpose === 'reset' ? 'Reset Password' : 'Verification');

  return `
  <div style="background:#f6f7fb;padding:24px;font-family:Arial,Helvetica,sans-serif;">
    <div style="max-width:560px;margin:auto;background:#ffffff;border-radius:12px;overflow:hidden;border:1px solid #e8ebf2;">
      <div style="padding:20px 24px;border-bottom:1px solid #eef1f6;">
        <h2 style="margin:0;font-size:20px;color:#111827">${appName}</h2>
      </div>
      <div style="padding:24px;">
        <p style="margin:0 0 12px;color:#111827;font-size:16px;">Hello ${email},</p>
        <p style="margin:0 0 16px;color:#374151;line-height:1.55;">Your OTP for <b>${purposeLabel}</b> is:</p>
        <div style="font-size:28px;font-weight:800;letter-spacing:6px;background:#f3f4f6;border-radius:10px;padding:16px;text-align:center;color:#111827;">
          ${code}
        </div>
        <p style="margin:14px 0 0;color:#6b7280;font-size:13px;">This code expires in ${minutes} minutes.</p>
      </div>
      <div style="padding:16px 24px;border-top:1px solid #eef1f6;font-size:12px;color:#6b7280;">
        If you didn’t request this, you can ignore this email.
      </div>
    </div>

    <!-- Arabic -->
    <div style="max-width:560px;margin:16px auto 0;color:#374151;font-size:14px;">
      <div dir="rtl" style="background:#ffffff;border:1px solid #e8ebf2;border-radius:12px;padding:16px;">
        <p style="margin:0 0 8px;">مرحباً ${email}،</p>
        <p style="margin:0 0 8px;">رمز التحقق الخاص بك هو:</p>
        <div style="font-size:26px;font-weight:800;letter-spacing:6px;background:#f3f4f6;border-radius:10px;padding:14px;text-align:center;color:#111827;">
          ${code}
        </div>
        <p style="margin:10px 0 0;font-size:12px;color:#6b7280;">تنتهي صلاحية الرمز خلال ${minutes} دقائق.</p>
      </div>
    </div>
  </div>`;
}

function otpEmailText({ email, code, purpose, minutes = 10 }) {
  const appName = env.app?.name || 'Masaar';
  const purposeLabel = purpose === 'signup' ? 'Sign up' : (purpose === 'reset' ? 'Reset Password' : 'Verification');
  return `${appName} - ${purposeLabel} OTP

Hello ${email},
Your OTP is: ${code}
Expires in ${minutes} minutes.

Arabic:
رمز التحقق الخاص بك: ${code} (صالح لمدة ${minutes} دقائق)`;
}

module.exports = { otpEmailHtml, otpEmailText };
