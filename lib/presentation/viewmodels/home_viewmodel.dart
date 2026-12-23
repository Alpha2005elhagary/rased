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
      _error = _friendly(e);
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void setModel(String m) {
    selectedModel = m;
    notifyListeners();
  }

  String _friendly(Object e) {
    final s = e.toString();
    if (s.contains('404') || s.toLowerCase().contains('collection') || s.toLowerCase().contains('database')) {
      return 'Appwrite database or collection is missing. See APPWRITE_SETUP.md.';
    }
    return s;
  }
}
