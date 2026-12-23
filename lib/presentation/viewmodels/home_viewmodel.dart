import 'package:flutter/foundation.dart';
import '../../data/repositories/prediction_repository.dart';
import '../../data/models/prediction.dart';

class HomeViewModel extends ChangeNotifier {
  final PredictionRepository repository;
  HomeViewModel(this.repository);

  bool _loading = false;
  bool get loading => _loading;
  String? _error;
  String? get error => _error;
  Prediction? _last;
  Prediction? get last => _last;
  bool _backendAlive = false;
  bool get backendAlive => _backendAlive;

  String selectedModel = 'vgg16';

  Future<void> checkBackend() async {
    _backendAlive = await repository.isBackendAlive();
    notifyListeners();
  }

  Future<void> classify(Uint8List bytes, String filename) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _last = await repository.classify(modelKey: selectedModel, bytes: bytes, filename: filename);
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void setModel(String m) {
    selectedModel = m;
    notifyListeners();
  }
}
