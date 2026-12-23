import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/constants/api_constants.dart';

class ApiService {
  final http.Client _client;
  ApiService({http.Client? client}) : _client = client ?? http.Client();

  Future<bool> health() async {
    try {
      final r = await _client.get(Uri.parse('${ApiConstants.baseUrl}${ApiConstants.health}'));
      return r.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<Map<String, dynamic>> classes() async {
    final r = await _client.get(Uri.parse('${ApiConstants.baseUrl}${ApiConstants.classes}'));
    if (r.statusCode != 200) throw Exception('classes failed: ${r.statusCode}');
    return jsonDecode(r.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> predict(String modelKey, List<int> bytes, String filename) async {
    final uri = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.predict}');
    final req = http.MultipartRequest('POST', uri);
    req.fields['model_name'] = modelKey;
    req.files.add(http.MultipartFile.fromBytes('file', bytes, filename: filename));
    final streamed = await _client.send(req);
    final r = await http.Response.fromStream(streamed);
    if (r.statusCode != 200) throw Exception('predict failed: ${r.statusCode} ${r.body}');
    return jsonDecode(r.body) as Map<String, dynamic>;
  }
}
