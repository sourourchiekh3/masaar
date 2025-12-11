
const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const morgan = require('morgan');
const router = require('./routes');
const { uploadRoot } = require('./lib/upload');
const path = require('path');

const app = express();
app.use(express.json());
app.use(express.urlencoded({ extended: true }));
app.use(cors({ origin: true, credentials: true }));
app.use(helmet());
app.use(morgan('dev'));

app.use('/api', router);
app.get('/health', (_req, res) => res.send({ ok: true }));
app.use('/uploads', express.static(uploadRoot));
app.use('/uploads', express.static(path.join(__dirname, '..', 'uploads')));

module.exports = { app };
