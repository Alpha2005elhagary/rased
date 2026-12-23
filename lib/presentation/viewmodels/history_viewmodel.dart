import 'package:flutter/foundation.dart';
import '../../data/repositories/prediction_repository.dart';
import '../../data/models/prediction.dart';

class HistoryViewModel extends ChangeNotifier {
  final PredictionRepository repository;
  HistoryViewModel(this.repository);

  bool _loading = false;
  bool get loading => _loading;
  String? _error;
  String? get error => _error;
  List<Prediction> _items = [];
  List<Prediction> get items => _items;

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _items = await repository.history();
    } catch (e) {
      _error = _friendly(e);
      _items = [];
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> clear() async {
    try {
      await repository.clearHistory();
      _items = [];
    } catch (e) {
      _error = _friendly(e);
    }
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
