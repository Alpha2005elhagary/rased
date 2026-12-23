class Prediction {
  final String? id;
  final String predictedClass;
  final double confidence;
  final Map<String, double> allProbabilities;
  final String modelUsed;
  final DateTime createdAt;

  Prediction({
    this.id,
    required this.predictedClass,
    required this.confidence,
    required this.allProbabilities,
    required this.modelUsed,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();
}
