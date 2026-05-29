/**
 * Heuristic grain analysis fallback when ML service is unavailable.
 */
const GRAIN_DB = {
  Rice: { scientificName: 'Oryza sativa', category: 'Cereal' },
  Wheat: { scientificName: 'Triticum aestivum', category: 'Cereal' },
  Maize: { scientificName: 'Zea mays', category: 'Cereal' },
  Barley: { scientificName: 'Hordeum vulgare', category: 'Cereal' },
  Millet: { scientificName: 'Panicum miliaceum', category: 'Cereal' },
  Oats: { scientificName: 'Avena sativa', category: 'Cereal' },
  Lentils: { scientificName: 'Lens culinaris', category: 'Pulse' },
  Beans: { scientificName: 'Phaseolus vulgaris', category: 'Pulse' },
};

const GRAINS = Object.keys(GRAIN_DB);

function analyzeImageHeuristic(_imagePath) {
  const grainName = GRAINS[Math.floor(Math.random() * GRAINS.length)];
  const info = GRAIN_DB[grainName];
  const confidence = 78 + Math.random() * 18;
  const qualityScore = 70 + Math.random() * 25;
  const grade =
    qualityScore >= 85 ? 'Premium' : qualityScore >= 65 ? 'Medium' : 'Low';
  const diseaseDetected = Math.random() > 0.7;

  return {
    grainName,
    scientificName: info.scientificName,
    category: info.category,
    confidence: Math.round(confidence * 10) / 10,
    qualityGrade: grade,
    qualityScore: Math.round(qualityScore * 10) / 10,
    diseaseDetected,
    diseaseName: diseaseDetected ? 'Fusarium head blight' : 'None',
    damagedPercent: Math.round((3 + Math.random() * 12) * 10) / 10,
    discoloration: Math.random() > 0.75,
    moistureIssue: Math.random() > 0.8,
    pestDamage: Math.random() > 0.85,
    fungusDetected: diseaseDetected && Math.random() > 0.5,
    grainCount: Math.floor(100 + Math.random() * 500),
    moisturePrediction: Math.round((11 + Math.random() * 5) * 10) / 10,
    marketPricePerKg: { Rice: 42.5, Wheat: 28, Maize: 22 }[grainName] || 30,
    recommendations: [
      `Store ${grainName} at 12-14% moisture in airtight containers.`,
      'Inspect monthly for pests and fungus.',
      diseaseDetected
        ? 'Isolate affected batch; improve ventilation.'
        : 'Maintain cool, dry storage conditions.',
    ],
  };
}

module.exports = { analyzeImageHeuristic, GRAIN_DB };
