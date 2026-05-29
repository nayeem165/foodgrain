/**
 * Grain image analysis endpoint — proxies to Python ML service or uses heuristic fallback.
 */
const express = require('express');
const fs = require('fs');
const path = require('path');
const { v4: uuidv4 } = require('uuid');
const { analyzeImageHeuristic } = require('../services/analysisService');
const { callMLService } = require('../services/mlClient');

const router = express.Router();

router.post('/', async (req, res) => {
  try {
    if (!req.file) {
      return res.status(400).json({ error: 'No image uploaded' });
    }

    const imagePath = req.file.path;
    let result;

    // Try Python ML microservice first
    try {
      result = await callMLService(imagePath);
    } catch {
      result = analyzeImageHeuristic(imagePath);
    }

    // Cleanup temp upload
    fs.unlink(imagePath, () => {});

    res.json({
      id: uuidv4(),
      ...result,
      createdAt: new Date().toISOString(),
    });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

module.exports = router;
