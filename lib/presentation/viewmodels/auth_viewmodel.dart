import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../data/datasources/remote/appwrite_service.dart';

class AuthViewModel extends ChangeNotifier {
  final AppwriteService appwrite;
  AuthViewModel({AppwriteService? appwrite}) : appwrite = appwrite ?? AppwriteService();

  bool _loading = false;
  bool get loading => _loading;
  String? _error;
  String? get error => _error;
  Map<String, dynamic>? _user;
  Map<String, dynamic>? get user => _user;

  Future<bool> checkSession() async {
    _user = await appwrite.getAccount();
    notifyListeners();
    return _user != null;
  }

  Future<bool> login(String email, String password) async {
    _loading = true; _error = null; notifyListeners();
    try {
      await appwrite.createEmailSession(email: email, password: password);
      _user = await appwrite.getAccount();
      _loading = false; notifyListeners();
      return _user != null;
    } catch (e) {
      _error = e.toString(); _loading = false; notifyListeners();
      return false;
    }
  }

  Future<bool> signup(String email, String password, String name) async {
    _loading = true; _error = null; notifyListeners();
    try {
      await appwrite.createAccount(email: email, password: password, name: name);
      await appwrite.createEmailSession(email: email, password: password);
      _user = await appwrite.getAccount();
      _loading = false; notifyListeners();
      return _user != null;
    } catch (e) {
      _error = e.toString(); _loading = false; notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await appwrite.logout();
    _user = null;
    notifyListeners();
  }

  Future<void> loginWithGoogle() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final uri = Uri.parse(appwrite.googleOAuthUrl());
      await launchUrl(uri, mode: LaunchMode.externalApplication);
      _loading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> handleOAuthCallback(Uri uri) async {
    final userId = uri.queryParameters['userId'];
    final secret = uri.queryParameters['secret'];
    final error = uri.queryParameters['error'];
    if (error != null) {
      _error = 'Google sign-in failed.';
      _loading = false;
      notifyListeners();
      return false;
    }
    if (userId == null || secret == null) {
      _error = 'No session returned.';
      _loading = false;
      notifyListeners();
      return false;
    }
    await appwrite.saveOAuthSession(userId, secret);
    _user = await appwrite.getAccount();
    _loading = false;
    notifyListeners();
    return _user != null;
  }
}
