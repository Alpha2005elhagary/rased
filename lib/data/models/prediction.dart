class Prediction {
  final int? id;
  final String predictedClass;
  final double confidence;
  final Map<String, double> allProbabilities;
  final String modelUsed;
  final String? imagePath;
  final DateTime createdAt;

  Prediction({
    this.id,
    required this.predictedClass,
    required this.confidence,
    required this.allProbabilities,
    required this.modelUsed,
    this.imagePath,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        'id': id,
        'predicted_class': predictedClass,
        'confidence': confidence,
        'all_probabilities': allProbabilities.entries.map((e) => '${e.key}:${e.value}').join(','),
        'model_used': modelUsed,
        'image_path': imagePath,
        'created_at': createdAt.toIso8601String(),
      };

  factory Prediction.fromMap(Map<String, dynamic> m) => Prediction(
        id: m['id'] as int?,
        predictedClass: m['predicted_class'] as String,
        confidence: (m['confidence'] as num).toDouble(),
        allProbabilities: _parseProb(m['all_probabilities'] as String?),
        modelUsed: m['model_used'] as String,
        imagePath: m['image_path'] as String?,
        createdAt: DateTime.parse(m['created_at'] as String),
      );

  static Map<String, double> _parseProb(String? s) {
    final out = <String, double>{};
    if (s == null || s.isEmpty) return out;
    for (final part in s.split(',')) {
      final kv = part.split(':');
      if (kv.length == 2) out[kv[0]] = double.tryParse(kv[1]) ?? 0.0;
    }
    return out;
  }
}
