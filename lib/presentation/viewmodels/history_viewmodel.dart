import 'package:flutter/foundation.dart';
import '../../data/repositories/prediction_repository.dart';
import '../../data/models/prediction.dart';

class HistoryViewModel extends ChangeNotifier {
  final PredictionRepository repository;
  HistoryViewModel(this.repository);

  bool _loading = false;
  bool get loading => _loading;
  List<Prediction> _items = [];
  List<Prediction> get items => _items;

  Future<void> load() async {
    _loading = true;
    notifyListeners();
    try {
      _items = await repository.history();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> clear() async {
    await repository.clearHistory();
    _items = [];
    notifyListeners();
  }
}
