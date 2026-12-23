import 'dart:convert';
import 'dart:typed_data';
import '../datasources/remote/api_service.dart';
import '../datasources/remote/appwrite_service.dart';
import '../../core/constants/appwrite_constants.dart';
import '../models/prediction.dart';

class PredictionRepository {
  final ApiService api;
  final AppwriteService appwrite;
  PredictionRepository({ApiService? api, AppwriteService? appwrite})
      : api = api ?? ApiService(),
        appwrite = appwrite ?? AppwriteService();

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
    await _save(pred);
    return pred;
  }

  Future<void> _save(Prediction p) async {
    await appwrite.createDocument(
      databaseId: AppwriteConstants.databaseId,
      collectionId: AppwriteConstants.predictionsCollection,
      data: {
        'predicted_class': p.predictedClass,
        'confidence': p.confidence,
        'all_probabilities': jsonEncode(p.allProbabilities),
        'model_used': p.modelUsed,
        'created_at': p.createdAt.toIso8601String(),
      },
    );
  }

  Future<List<Prediction>> history() async {
    final res = await appwrite.listDocuments(
      databaseId: AppwriteConstants.databaseId,
      collectionId: AppwriteConstants.predictionsCollection,
      queries: ['orderDesc("created_at")'],
    );
    final docs = (res['documents'] as List<dynamic>? ?? []);
    return docs.map((d) {
      final data = d as Map<String, dynamic>;
      final probsRaw = data['all_probabilities'];
      Map<String, dynamic> probsMap = {};
      if (probsRaw is String) {
        try {
          probsMap = jsonDecode(probsRaw) as Map<String, dynamic>;
        } catch (_) {}
      } else if (probsRaw is Map) {
        probsMap = Map<String, dynamic>.from(probsRaw);
      }
      final probs = probsMap.map((k, v) => MapEntry(k, (v as num).toDouble()));
      return Prediction(
        id: d['\$id']?.toString() ?? d['id']?.toString(),
        predictedClass: data['predicted_class'] as String,
        confidence: (data['confidence'] as num).toDouble(),
        allProbabilities: probs,
        modelUsed: data['model_used'] as String,
        createdAt: DateTime.parse(data['created_at'] as String),
      );
    }).toList();
  }

  Future<void> deleteHistory(String id) async {
    await appwrite.deleteDocument(
      databaseId: AppwriteConstants.databaseId,
      collectionId: AppwriteConstants.predictionsCollection,
      documentId: id,
    );
  }

  Future<void> clearHistory() async {
    final res = await appwrite.listDocuments(
      databaseId: AppwriteConstants.databaseId,
      collectionId: AppwriteConstants.predictionsCollection,
    );
    final docs = (res['documents'] as List<dynamic>? ?? []);
    for (final d in docs) {
      final id = (d['\$id'] ?? d['id']).toString();
      await appwrite.deleteDocument(
        databaseId: AppwriteConstants.databaseId,
        collectionId: AppwriteConstants.predictionsCollection,
        documentId: id,
      );
    }
  }
}
