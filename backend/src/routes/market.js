/**
 * Mock market prices — replace with real agri-market API in production.
 */
const express = require('express');

const router = express.Router();

const PRICES = {
  Rice: 42.5,
  Wheat: 28.0,
  Maize: 22.0,
  Barley: 24.5,
  Millet: 35.0,
  Oats: 32.0,
  Lentils: 95.0,
  Beans: 78.0,
  Corn: 22.0,
  Pulses: 85.0,
  Sorghum: 26.0,
  Quinoa: 120.0,
};

router.get('/', (_, res) => {
  res.json(PRICES);
});

module.exports = router;
