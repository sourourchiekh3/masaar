// src/controllers/invite.controller.js
const { AppDataSource } = require('../config/data-source');
const Invite = require('../entities/Invite');
const User = require('../entities/User');
const crypto = require('crypto');
const { sendMail } = require('../lib/mailer');

// GET /api/admin/invites
async function listInvites(_req, res) {
  const repo = AppDataSource.getRepository(Invite);
  const invites = await repo.find({ order: { createdAt: 'DESC' } });
  res.json({ data: invites });
}

// POST /api/admin/invites  { email, role? }
async function createInvite(req, res) {
  let { email, role } = req.body || {};
  email = (email || '').trim().toLowerCase();
  role = role || 'coach';

  if (!email || !email.includes('@')) {
    return res.status(400).json({ error: 'valid email required' });
  }
  if (!['coach', 'admin'].includes(role)) {
    return res.status(400).json({ error: 'role must be coach|admin' });
  }

  const userRepo = AppDataSource.getRepository(User);
  const existingUser = await userRepo.findOne({ where: { email } });
  if (existingUser) {
    return res.status(400).json({ error: 'user already exists' });
  }

  const repo = AppDataSource.getRepository(Invite);

  const token = crypto.randomBytes(24).toString('hex');
  const expiresAt = new Date(Date.now() + 7 * 24 * 60 * 60 * 1000); // 7 jours

  let invite = repo.create({
    email,
    role,
    token,
    expiresAt,
    invitedBy: req.user || null,
  });
  invite = await repo.save(invite);

  const baseUrl = process.env.INVITE_BASE_URL || 'https://example.com/invite';
  const link = `${baseUrl}?token=${token}`;

  try {
    await sendMail({
      to: email,
      subject: 'Invitation — Masaar',
      html: `
        <div style="font-family:sans-serif">
          <p>Vous avez été invité(e) à rejoindre <b>Masaar</b> en tant que <b>${role}</b>.</p>
          <p>Cliquez sur le lien suivant pour terminer votre inscription :</p>
          <p><a href="${link}">${link}</a></p>
        </div>`,
      text: `Vous avez été invité(e) sur Masaar (${role}). Lien : ${link}`,
    });
  } catch (e) {
    // on garde l'invite même si l’email a planté
    console.error('sendMail invite error:', e);
  }

  return res.status(201).json({ data: invite });
}

// (optionnel pour plus tard) POST /api/auth/invite/accept { token, fullName, password? }
// ici tu créeras réellement l’utilisateur en utilisant le même helper de hash
// que ton auth.controller (loginPassword).

module.exports = {
  listInvites,
  createInvite,
};
