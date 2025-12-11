const {
  requestOtp,
  signupWithOtp,
  resetPasswordWithOtp,
  loginWithPassword,
} = require('../services/auth.service');

// POST /api/auth/otp/request { email, purpose: 'signup' | 'reset' }
async function otpRequest(req, res) {
  const email = (req.body?.email || '').toString().trim();
  const purpose = (req.body?.purpose || '').toString().trim();
  if (!email.includes('@') || !['signup','reset'].includes(purpose)) {
    return res.status(400).json({ error: 'Invalid email or purpose' });
  }
  try {
    const { ok, devCode } = await requestOtp(email, purpose);
    return res.json({ ok: !!ok, devCode: devCode || null });
  } catch (e) {
    return res.status(500).json({ error: 'Could not send code' });
  }
}

// POST /api/auth/otp/verify
// signup: { email, purpose:'signup', code, fullName?, password? } -> token+user
// reset:  { email, purpose:'reset',  code, newPassword }         -> ok:true
// POST /api/auth/otp/verify
// signup: { email, purpose:'signup', code, fullName?, password? } -> token+user
// reset:  { email, purpose:'reset',  code, newPassword }         -> ok:true
// login:  { email, purpose:'login',  code }                      -> token+user
async function otpVerify(req, res) {
  const { email = '', purpose = '', code = '' } = req.body || {};
  try {
    if (purpose === 'signup') {
      const { fullName = 'User', password } = req.body || {};
      const out = await signupWithOtp({ email, code, fullName, password });
      return res.json(out);
    } else if (purpose === 'reset') {
      const { newPassword = '' } = req.body || {};
      const out = await resetPasswordWithOtp({ email, code, newPassword });
      return res.json(out);
    } 
    return res.status(400).json({ error: 'Invalid purpose' });
  } catch (e) {
    return res.status(400).json({ error: e.message || 'Verification failed' });
  }
}
// POST /api/auth/login  { email, password }
async function loginPassword(req, res) {
  const email = (req.body?.email || '').toString().trim().toLowerCase();
  const password = (req.body?.password || '').toString();

  if (!email.includes('@') || !password) {
    return res.status(400).json({ error: 'Email and password are required' });
  }

  try {
    const out = await loginWithPassword({ email, password });
    return res.json(out); // { token, user }
  } catch (e) {
    if (e.message === 'Invalid credentials') {
      return res.status(401).json({ error: 'Invalid credentials' });
    }
    console.error('login error', e);
    return res.status(500).json({ error: 'Login failed' });
  }
}

module.exports = { otpRequest, otpVerify,loginPassword, };
