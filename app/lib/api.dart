import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'config.dart';

class ApiException implements Exception {
  final String message;
  ApiException(this.message);
  @override
  String toString() => message;
}

class Session {
  static String? token;
  static Map<String, dynamic>? user;

  static Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    token = p.getString('token');
    final u = p.getString('user');
    user = u == null ? null : jsonDecode(u) as Map<String, dynamic>;
  }

  static Future<void> save(String t, Map<String, dynamic> u) async {
    token = t;
    user = u;
    final p = await SharedPreferences.getInstance();
    await p.setString('token', t);
    await p.setString('user', jsonEncode(u));
  }

  static Future<void> clear() async {
    token = null;
    user = null;
    final p = await SharedPreferences.getInstance();
    await p.clear();
  }

  static String get userId => user!['id'] as String;
}

class Api {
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

  static Future<void> _auth(String path, Map<String, String> data) async {
    final r = await http.post(Uri.parse('$baseUrl/auth/$path'), headers: _h, body: jsonEncode(data));
    final b = _parse(r) as Map<String, dynamic>;
    await Session.save(b['token'] as String, b['user'] as Map<String, dynamic>);
  }

  static Future<void> login(String email, String password) => _auth('login', {'email': email, 'password': password});
  static Future<void> register(String name, String email, String password) =>
      _auth('register', {'name': name, 'email': email, 'password': password});

  static Future<List<dynamic>> conversations() async =>
      _parse(await http.get(Uri.parse('$baseUrl/conversations'), headers: _h)) as List<dynamic>;

  static Future<List<dynamic>> messages(String id) async =>
      _parse(await http.get(Uri.parse('$baseUrl/conversations/$id/messages'), headers: _h)) as List<dynamic>;

  static Future<Map<String, dynamic>?> lookup(String email) async {
    final r = await http.get(Uri.parse('$baseUrl/auth/lookup?email=${Uri.encodeQueryComponent(email)}'), headers: _h);
    final b = _parse(r);
    return b == null ? null : b as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> startChat(String userId) async {
    final r = await http.post(Uri.parse('$baseUrl/conversations'),
        headers: _h, body: jsonEncode({'memberIds': [userId]}));
    return _parse(r) as Map<String, dynamic>;
  }
}
