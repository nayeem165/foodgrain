/// Static grain metadata: scientific names, categories, storage tips.
class GrainDatabase {
  GrainDatabase._();

  static const Map<String, GrainInfo> grains = {
    'Rice': GrainInfo(
      scientificName: 'Oryza sativa',
      category: 'Cereal',
      storageTips: 'Store in airtight containers at 12-14% moisture. Keep cool and dry.',
      prevention: 'Use hermetic storage bags to prevent weevils and fungus.',
    ),
    'Wheat': GrainInfo(
      scientificName: 'Triticum aestivum',
      category: 'Cereal',
      storageTips: 'Maintain moisture below 13%. Aerate bins regularly.',
      prevention: 'Apply phosphine fumigation if pest signs appear.',
    ),
    'Maize': GrainInfo(
      scientificName: 'Zea mays',
      category: 'Cereal',
      storageTips: 'Dry to 13-14% moisture before storage. Avoid ground contact.',
      prevention: 'Monitor for aflatoxin; discard moldy kernels.',
    ),
    'Barley': GrainInfo(
      scientificName: 'Hordeum vulgare',
      category: 'Cereal',
      storageTips: 'Store below 14% moisture in ventilated silos.',
      prevention: 'Control rodent access with sealed containers.',
    ),
    'Millet': GrainInfo(
      scientificName: 'Panicum miliaceum',
      category: 'Cereal',
      storageTips: 'Keep in dry, shaded areas. Shelf life ~1 year when dry.',
      prevention: 'Sun-dry before storage to reduce insect infestation.',
    ),
    'Oats': GrainInfo(
      scientificName: 'Avena sativa',
      category: 'Cereal',
      storageTips: 'Store at low humidity; oats absorb moisture easily.',
      prevention: 'Use diatomaceous earth for natural pest control.',
    ),
    'Lentils': GrainInfo(
      scientificName: 'Lens culinaris',
      category: 'Pulse',
      storageTips: 'Cool, dry storage. Moisture below 12%.',
      prevention: 'Freeze for 48 hours to kill eggs before long storage.',
    ),
    'Beans': GrainInfo(
      scientificName: 'Phaseolus vulgaris',
      category: 'Pulse',
      storageTips: 'Airtight containers with oxygen absorbers extend shelf life.',
      prevention: 'Inspect regularly for bruchid beetles.',
    ),
    'Corn': GrainInfo(
      scientificName: 'Zea mays',
      category: 'Cereal',
      storageTips: 'Same as maize — dry thoroughly and elevate from floor.',
      prevention: 'Test for mycotoxins in humid climates.',
    ),
    'Pulses': GrainInfo(
      scientificName: 'Fabaceae family',
      category: 'Pulse',
      storageTips: 'Uniform drying; avoid mixing damp and dry lots.',
      prevention: 'Neem leaves or food-grade silica gel reduce pests.',
    ),
    'Sorghum': GrainInfo(
      scientificName: 'Sorghum bicolor',
      category: 'Cereal',
      storageTips: 'Highly drought-resistant; store at 12% moisture.',
      prevention: 'Clean bins before new harvest storage.',
    ),
    'Quinoa': GrainInfo(
      scientificName: 'Chenopodium quinoa',
      category: 'Pseudo-cereal',
      storageTips: 'Refrigerate for long-term; vacuum-seal for best quality.',
      prevention: 'Protect from moths with bay leaves in storage.',
    ),
  };

  static GrainInfo getInfo(String grainName) {
    return grains[grainName] ??
        GrainInfo(
          scientificName: 'Unknown species',
          category: 'Grain',
          storageTips: 'Store in cool, dry, ventilated conditions.',
          prevention: 'Regular inspection and moisture monitoring recommended.',
        );
  }
}

class GrainInfo {
  const GrainInfo({
    required this.scientificName,
    required this.category,
    required this.storageTips,
    required this.prevention,
  });

  final String scientificName;
  final String category;
  final String storageTips;
  final String prevention;
}
