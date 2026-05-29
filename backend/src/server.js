/**
 * GrainVision AI — Express API server
 * Routes: /api/analyze, /api/chat, /api/market-prices, /api/health
 */
require('dotenv').config();
const express = require('express');
const cors = require('cors');
const multer = require('multer');
const path = require('path');
const fs = require('fs');
const { v4: uuidv4 } = require('uuid');

const analyzeRouter = require('./routes/analyze');
const chatRouter = require('./routes/chat');
const marketRouter = require('./routes/market');

const app = express();
const PORT = process.env.PORT || 3000;

// Ensure upload directory exists
const uploadDir = path.join(__dirname, '../uploads');
if (!fs.existsSync(uploadDir)) fs.mkdirSync(uploadDir, { recursive: true });

const upload = multer({ dest: uploadDir });

app.use(cors());
app.use(express.json());
app.use('/uploads', express.static(uploadDir));

app.get('/api/health', (_, res) => {
  res.json({ status: 'ok', service: 'GrainVision API', version: '1.0.0' });
});

app.use('/api/analyze', upload.single('image'), analyzeRouter);
app.use('/api/chat', chatRouter);
app.use('/api/market-prices', marketRouter);

app.use((err, _req, res, _next) => {
  console.error(err);
  res.status(500).json({ error: err.message || 'Internal server error' });
});

app.listen(PORT, () => {
  console.log(`GrainVision API running on http://localhost:${PORT}`);
});
