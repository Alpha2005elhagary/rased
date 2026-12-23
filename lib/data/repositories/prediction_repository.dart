import 'dart:typed_data';
import '../datasources/remote/api_service.dart';
import '../datasources/local/database_helper.dart';
import '../models/prediction.dart';

class PredictionRepository {
  final ApiService api;
  final DatabaseHelper db;
  PredictionRepository({ApiService? api, DatabaseHelper? db})
      : api = api ?? ApiService(),
        db = db ?? DatabaseHelper.instance;

  Future<bool> isBackendAlive() => api.health();

  Future<Prediction> classify({
    required String modelKey,
    required Uint8List bytes,
    required String filename,
  }) async {
    final json = await api.predict(modelKey, bytes.toList(), filename);
    final probs = (json['all_probabilities'] as Map<String, dynamic>)
        .map((k, v) => MapEntry(k, (v as num).toDouble()));
    final pred = Prediction(
      predictedClass: json['predicted_class'] as String,
      confidence: (json['confidence'] as num).toDouble(),
      allProbabilities: probs,
      modelUsed: json['model_used'] as String,
    );
    await db.insert(pred);
    return pred;
  }

  Future<List<Prediction>> history() => db.getAll();
  Future<void> deleteHistory(int id) => db.delete(id).then((_) {});
  Future<void> clearHistory() => db.clear().then((_) {});
}
