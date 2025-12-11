// src/config/env.js
require('dotenv').config();

const env = {
  isDev: process.env.NODE_ENV !== 'production',

  jwtSecret: process.env.JWT_SECRET || 'dev_jwt_secret_change_me',

  db: {
    host: process.env.DB_HOST || '127.0.0.1',
    port: Number(process.env.DB_PORT || 5432),
    user: process.env.DB_USER || 'postgres',
    pass: process.env.DB_PASSWORD || 'postgres',
    name: process.env.DB_NAME || 'masaar',
  },

  smtp: {
    host: process.env.SMTP_HOST || 'smtp.gmail.com',
    port: Number(process.env.SMTP_PORT || 465),
    user: process.env.SMTP_USER || '',
    pass: process.env.SMTP_PASS || '',
  },

  mail: {
    from: process.env.MAIL_FROM || 'Masaar Afiya <masaralaafiya@gmail.com>',
  },

  app: {
    name: process.env.APP_NAME || 'Masaar Afiya',
    deepLinkScheme: process.env.APP_DEEP_LINK_SCHEME || 'masar',
    webBaseUrl: process.env.APP_WEB_BASE_URL || 'http://localhost:3000',
    resetWebPath: process.env.RESET_WEB_PATH || '/reset',
    supportEmail: process.env.SUPPORT_EMAIL || 'support@example.com',
  },

  server: {
    host: process.env.HOST || '0.0.0.0',
    port: Number(process.env.PORT || 4000),
  },

  // 👉 PayTabs ici, au niveau racine
  paytabsProfileId: process.env.PAYTABS_PROFILE_ID,
  paytabsServerKey: process.env.PAYTABS_SERVER_KEY,
  paytabsBaseUrl: process.env.PAYTABS_BASE_URL,
  paytabsReturnUrl: process.env.PAYTABS_RETURN_URL,
  paytabsCallbackUrl: process.env.PAYTABS_CALLBACK_URL,
};

module.exports = { env };
