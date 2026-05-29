/**
 * Rule-based agriculture chatbot with multi-language keyword support.
 */
const REPLIES = {
  en: {
    storage:
      'Store grains at 12-14% moisture in airtight containers. Elevate from ground and inspect monthly.',
    rice: 'Rice (Oryza sativa): dry to 14% moisture. Use hermetic bags in humid climates.',
    wheat:
      'Wheat: keep moisture below 13%. Aerate bins and monitor for rust and smut.',
    disease:
      'Common issues: Fusarium, aflatoxin, smut. Discard moldy batches and improve ventilation.',
    moisture: 'Use a moisture meter. Target 12-14% for cereals, below 12% for pulses.',
    default:
      'Ask about storage, specific grains, diseases, moisture, or farming practices.',
  },
  hi: {
    storage:
      'अनाज को 12-14% नमी पर एयरटाइट कंटेनर में रखें। जमीन से ऊपर रखें।',
    default: 'भंडारण, रोग, या विशिष्ट अनाज के बारे में पूछें।',
  },
};

function getChatReply(message, language = 'en') {
  const lang = REPLIES[language] || REPLIES.en;
  const lower = message.toLowerCase();

  if (lower.includes('storage') || lower.includes('store')) return lang.storage;
  if (lower.includes('rice')) return lang.rice || REPLIES.en.rice;
  if (lower.includes('wheat')) return lang.wheat || REPLIES.en.wheat;
  if (lower.includes('disease') || lower.includes('fungus'))
    return lang.disease || REPLIES.en.disease;
  if (lower.includes('moisture')) return lang.moisture || REPLIES.en.moisture;

  return lang.default || REPLIES.en.default;
}

module.exports = { getChatReply };
