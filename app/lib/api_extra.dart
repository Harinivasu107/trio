import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api.dart';
import 'config.dart';

/// Feed and Team Tasks endpoints.
class Api2 {
  static Map<String, String> get _h => {
        'Content-Type': 'application/json',
        if (Session.token != null) 'Authorization': 'Bearer ${Session.token}',
      };

  static dynamic _parse(http.Response r) {
    final body = r.body.isEmpty ? null : jsonDecode(r.body);
    if (r.statusCode >= 400) {
      final m = body is Map ? body['message'] : null;
      throw ApiException(m is List ? m.join(', ') : (m ?? 'Request failed (${r.statusCode})').toString());
    }
    return body;
  }

  static Future<dynamic> _get(String p) async => _parse(await http.get(Uri.parse('$baseUrl$p'), headers: _h));
  static Future<dynamic> _post(String p, Map data) async =>
      _parse(await http.post(Uri.parse('$baseUrl$p'), headers: _h, body: jsonEncode(data)));
  static Future<dynamic> _patch(String p, Map data) async =>
      _parse(await http.patch(Uri.parse('$baseUrl$p'), headers: _h, body: jsonEncode(data)));

  // Feed
  static Future<List<dynamic>> posts() async => await _get('/posts') as List<dynamic>;
  static Future<void> createPost(String body, {String? imageUrl}) =>
      _post('/posts', {'body': body, if (imageUrl != null) 'imageUrl': imageUrl});
  static Future<Map<String, dynamic>> like(String id) async => await _post('/posts/$id/like', {}) as Map<String, dynamic>;

  // Teams and tasks
  static Future<List<dynamic>> teams() async => await _get('/teams') as List<dynamic>;
  static Future<void> createTeam(String name) => _post('/teams', {'name': name});
  static Future<void> addMember(String teamId, String email) => _post('/teams/$teamId/members', {'email': email});
  static Future<List<dynamic>> tasks(String teamId) async => await _get('/teams/$teamId/tasks') as List<dynamic>;
  static Future<void> createTask(String teamId, String title, String priority, {String? assigneeId}) =>
      _post('/teams/$teamId/tasks', {'title': title, 'priority': priority, if (assigneeId != null) 'assigneeId': assigneeId});
  static Future<void> setStatus(String taskId, String status) => _patch('/tasks/$taskId', {'status': status});

  // Media and stories
  static String mediaUrl(String path) => '$baseUrl$path';

  /// Uploads an image file and returns its server path (e.g. /files/abc.jpg).
  static Future<String> uploadImage(String filePath) async {
    final req = http.MultipartRequest('POST', Uri.parse('$baseUrl/uploads'))
      ..headers['Authorization'] = 'Bearer ${Session.token}'
      ..files.add(await http.MultipartFile.fromPath('file', filePath));
    final res = await http.Response.fromStream(await req.send());
    return (_parse(res) as Map<String, dynamic>)['url'] as String;
  }

  static Future<List<dynamic>> stories() async => await _get('/stories') as List<dynamic>;
  static Future<void> createStory(String mediaPath, {String? caption}) =>
      _post('/stories', {'mediaUrl': mediaPath, if (caption != null && caption.isNotEmpty) 'caption': caption});
}
