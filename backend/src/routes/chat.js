/**
 * Agriculture AI chatbot — rule-based with optional OpenAI integration.
 */
const express = require('express');
const { getChatReply } = require('../services/chatService');

const router = express.Router();

router.post('/', (req, res) => {
  const { message, language = 'en' } = req.body;
  if (!message) {
    return res.status(400).json({ error: 'message is required' });
  }
  const reply = getChatReply(message, language);
  res.json({ reply });
});

module.exports = router;
