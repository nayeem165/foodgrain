/// Model representing a grain scan analysis result.
class ScanResultModel {
  ScanResultModel({
    required this.id,
    required this.grainName,
    required this.scientificName,
    required this.category,
    required this.confidence,
    required this.qualityGrade,
    required this.qualityScore,
    required this.diseaseDetected,
    required this.diseaseName,
    required this.damagedPercent,
    required this.discoloration,
    required this.moistureIssue,
    required this.pestDamage,
    required this.fungusDetected,
    required this.grainCount,
    required this.moisturePrediction,
    required this.recommendations,
    required this.imagePath,
    required this.createdAt,
    this.marketPricePerKg,
    this.isOffline = false,
  });

  final String id;
  final String grainName;
  final String scientificName;
  final String category;
  final double confidence;
  final String qualityGrade;
  final double qualityScore;
  final bool diseaseDetected;
  final String diseaseName;
  final double damagedPercent;
  final bool discoloration;
  final bool moistureIssue;
  final bool pestDamage;
  final bool fungusDetected;
  final int grainCount;
  final double moisturePrediction;
  final List<String> recommendations;
  final String imagePath;
  final DateTime createdAt;
  final double? marketPricePerKg;
  final bool isOffline;

  Map<String, dynamic> toJson() => {
        'id': id,
        'grainName': grainName,
        'scientificName': scientificName,
        'category': category,
        'confidence': confidence,
        'qualityGrade': qualityGrade,
        'qualityScore': qualityScore,
        'diseaseDetected': diseaseDetected,
        'diseaseName': diseaseName,
        'damagedPercent': damagedPercent,
        'discoloration': discoloration,
        'moistureIssue': moistureIssue,
        'pestDamage': pestDamage,
        'fungusDetected': fungusDetected,
        'grainCount': grainCount,
        'moisturePrediction': moisturePrediction,
        'recommendations': recommendations,
        'imagePath': imagePath,
        'createdAt': createdAt.toIso8601String(),
        'marketPricePerKg': marketPricePerKg,
        'isOffline': isOffline,
      };

  factory ScanResultModel.fromJson(Map<String, dynamic> json) {
    return ScanResultModel(
      id: json['id'] as String,
      grainName: json['grainName'] as String,
      scientificName: json['scientificName'] as String? ?? '',
      category: json['category'] as String? ?? 'Grain',
      confidence: (json['confidence'] as num).toDouble(),
      qualityGrade: json['qualityGrade'] as String,
      qualityScore: (json['qualityScore'] as num?)?.toDouble() ?? 0,
      diseaseDetected: json['diseaseDetected'] as bool? ?? false,
      diseaseName: json['diseaseName'] as String? ?? 'None',
      damagedPercent: (json['damagedPercent'] as num?)?.toDouble() ?? 0,
      discoloration: json['discoloration'] as bool? ?? false,
      moistureIssue: json['moistureIssue'] as bool? ?? false,
      pestDamage: json['pestDamage'] as bool? ?? false,
      fungusDetected: json['fungusDetected'] as bool? ?? false,
      grainCount: json['grainCount'] as int? ?? 0,
      moisturePrediction:
          (json['moisturePrediction'] as num?)?.toDouble() ?? 12.0,
      recommendations: (json['recommendations'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      imagePath: json['imagePath'] as String? ?? '',
      createdAt: DateTime.parse(json['createdAt'] as String),
      marketPricePerKg: (json['marketPricePerKg'] as num?)?.toDouble(),
      isOffline: json['isOffline'] as bool? ?? false,
    );
  }
}
