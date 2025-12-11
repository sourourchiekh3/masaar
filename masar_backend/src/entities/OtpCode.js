const { EntitySchema } = require('typeorm');

const OtpCode = new EntitySchema({
  name: 'OtpCode',
  tableName: 'otp_codes',
  columns: {
    id: { primary: true, type: 'uuid', generated: 'uuid' },
    email: { type: 'varchar' },
    purpose: { type: 'varchar' }, // 'signup' | 'reset' (تنجم تزيد 'login' لاحقاً)
    code: { type: 'varchar' },    // 6 digits
    expiresAt: { type: 'timestamptz' },
    usedAt: { type: 'timestamptz', nullable: true },
    createdAt: { type: 'timestamptz', createDate: true },
    attempts: { type: 'int', default: 0 },
  },
  indices: [
    { name: 'idx_otp_email_purpose', columns: ['email', 'purpose'] },
  ],
});

module.exports = OtpCode;
