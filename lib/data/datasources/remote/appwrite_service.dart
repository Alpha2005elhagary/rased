import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/constants/appwrite_constants.dart';

class AppwriteService {
  final String endpoint = AppwriteConstants.endpoint;
  final String projectId = AppwriteConstants.projectId;

  Uri _u(String path) => Uri.parse('$endpoint$path');

  String get _cookieName => 'a_session_$projectId';

  Future<Map<String, String>> _headers() async {
    final cookie = await _sessionCookie();
    return {
      'X-Appwrite-Project': projectId,
      'Content-Type': 'application/json',
      if (cookie != null) 'Cookie': '$_cookieName=$cookie',
    };
  }

  Future<String?> _sessionCookie() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('appwrite_session_cookie');
  }

  Future<void> _saveCookie(String cookie) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('appwrite_session_cookie', cookie);
  }

  Future<void> _clearCookie() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('appwrite_session_cookie');
  }

  /// Extract the base64 cookie value from a Set-Cookie response header.
  String? _extractCookie(http.Response res) {
    final cookieHeader = res.headers['set-cookie'];
    if (cookieHeader == null || cookieHeader.isEmpty) return null;
    final idx = cookieHeader.indexOf('$_cookieName=');
    if (idx < 0) {
      // try legacy
      final lidx = cookieHeader.indexOf('a_session_${projectId}_legacy=');
      if (lidx < 0) return null;
      return _extractAt(cookieHeader, lidx, 'a_session_${projectId}_legacy'.length);
    }
    return _extractAt(cookieHeader, idx, _cookieName.length);
  }

  String? _extractAt(String header, int idx, int nameLen) {
    final start = idx + nameLen + 1;
    var end = header.indexOf(';', start);
    if (end < 0) end = header.length;
    final raw = header.substring(start, end).trim();
    return raw.isEmpty ? null : raw;
  }

  // --- Database ---
  Future<Map<String, dynamic>> createDocument({
    required String databaseId,
    required String collectionId,
    required Map<String, dynamic> data,
  }) async {
    final res = await http.post(
      _u('/databases/$databaseId/collections/$collectionId/documents'),
      headers: await _headers(),
      body: jsonEncode({'documentId': 'unique()', 'data': data}),
    );
    if (res.statusCode >= 400) {
      throw Exception('createDocument failed: ${res.statusCode} ${res.body}');
    }
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> listDocuments({
    required String databaseId,
    required String collectionId,
    List<String> queries = const [],
  }) async {
    var url = '$endpoint/databases/$databaseId/collections/$collectionId/documents';
    if (queries.isNotEmpty) {
      final qs = queries.map((q) => 'queries[]=${Uri.encodeComponent(q)}').join('&');
      url = '$url?$qs';
    }
    final res = await http.get(Uri.parse(url), headers: await _headers());
    if (res.statusCode >= 400) {
      throw Exception('listDocuments failed: ${res.statusCode} ${res.body}');
    }
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<void> deleteDocument({
    required String databaseId,
    required String collectionId,
    required String documentId,
  }) async {
    final res = await http.delete(
      _u('/databases/$databaseId/collections/$collectionId/documents/$documentId'),
      headers: await _headers(),
    );
    if (res.statusCode >= 400 && res.statusCode != 404) {
      throw Exception('deleteDocument failed: ${res.statusCode} ${res.body}');
    }
  }

  // --- Auth ---
  Future<void> createAccount({required String email, required String password, String? name}) async {
    final res = await http.post(
      _u('/account'),
      headers: {'X-Appwrite-Project': projectId, 'Content-Type': 'application/json'},
      body: jsonEncode({'userId': 'unique()', 'email': email, 'password': password, 'name': name ?? email}),
    );
    if (res.statusCode >= 400) {
      throw Exception('createAccount failed: ${res.statusCode} ${res.body}');
    }
  }

  Future<void> createEmailSession({required String email, required String password}) async {
    final res = await http.post(
      _u('/account/sessions/email'),
      headers: {'X-Appwrite-Project': projectId, 'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    if (res.statusCode >= 400) {
      throw Exception('login failed: ${res.statusCode} ${res.body}');
    }
    final cookie = _extractCookie(res);
    if (cookie == null) {
      throw Exception('login failed: no session cookie returned');
    }
    await _saveCookie(cookie);
  }

  Future<void> createSessionFromToken({required String userId, required String secret}) async {
    final res = await http.post(
      _u('/account/sessions/token'),
      headers: {'X-Appwrite-Project': projectId, 'Content-Type': 'application/json'},
      body: jsonEncode({'userId': userId, 'secret': secret}),
    );
    if (res.statusCode >= 400) {
      throw Exception('session creation failed: ${res.statusCode} ${res.body}');
    }
    final cookie = _extractCookie(res);
    if (cookie == null) {
      throw Exception('session creation failed: no session cookie returned');
    }
    await _saveCookie(cookie);
  }

  Future<Map<String, dynamic>?> getAccount() async {
    final cookie = await _sessionCookie();
    if (cookie == null) return null;
    final res = await http.get(_u('/account'), headers: await _headers());
    if (res.statusCode >= 400) return null;
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<void> logout() async {
    final cookie = await _sessionCookie();
    if (cookie != null) {
      await http.delete(_u('/account/sessions/current'), headers: await _headers());
    }
    await _clearCookie();
  }

  // --- Google OAuth ---
  String googleOAuthUrl() {
    final cb = 'appwrite-callback-$projectId://';
    final success = Uri.encodeComponent(cb);
    final failure = Uri.encodeComponent('${cb}error=1');
    return '$endpoint/account/sessions/oauth2/google?project=$projectId&success=$success&failure=$failure';
  }

  Future<void> saveOAuthSession(String userId, String secret) async {
    await createSessionFromToken(userId: userId, secret: secret);
  }
}
