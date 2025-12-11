const { app } = require('./app');
const { AppDataSource } = require('./config/data-source');
const { env } = require('./config/env');
const { seed } = require('./config/seed');

const HOST = env.server.host;                // '0.0.0.0' par défaut
const PORT = env.server.port;                // 4000 par défaut

AppDataSource.initialize()
  .then(async () => {
    await seed();
    app.listen(PORT, HOST, () => {
  const urlLocal = HOST === '0.0.0.0' ? `http://localhost:${PORT}` : `http://${HOST}:${PORT}`;
  console.log(`API up on ${urlLocal}`);
  console.log(`Health: ${urlLocal}/api/health`);
});
  })
  .catch((err) => {
    console.error('DataSource init error', err);
    process.exit(1);
  });


