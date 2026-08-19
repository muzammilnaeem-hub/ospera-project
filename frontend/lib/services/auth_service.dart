import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static String get base {
    // For web: ALWAYS use localhost
    if (kIsWeb) {
      return 'http://localhost:5000';
    }
    // For mobile: check .env, then fall back to Android emulator IP
    final envUrl = dotenv.env['API_BASE_URL'];
    return (envUrl != null && envUrl.isNotEmpty)
        ? envUrl
        : 'http://10.0.2.2:5000';
  }

  static Future<Map<String, dynamic>> signup(Map<String, dynamic> body) async {
    final url = Uri.parse('$base/api/auth/signup');
    try {
      final res = await http.post(
        url,
        body: jsonEncode(body),
        headers: {'Content-Type': 'application/json'},
      );
      if (res.statusCode == 200 || res.statusCode == 201) {
        return {'ok': true, 'data': jsonDecode(res.body)};
      } else {
        return {'ok': false, 'msg': jsonDecode(res.body)['msg'] ?? res.body};
      }
    } catch (e) {
      return {'ok': false, 'msg': e.toString()};
    }
  }

  static Future<Map<String, dynamic>> login(
    String email,
    String password,
  ) async {
    final url = Uri.parse('$base/api/auth/login');
    try {
      final res = await http.post(
        url,
        body: jsonEncode({'email': email, 'password': password}),
        headers: {'Content-Type': 'application/json'},
      );
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', data['token']);
        await prefs.setString('role', data['role']);
        await prefs.setString('name', data['name'] ?? '');
        await prefs.setString(
          'userId',
          data['user']?['_id']?.toString() ??
              data['user']?['id']?.toString() ??
              '',
        );
        return {'ok': true, 'data': data};
      } else {
        return {'ok': false, 'msg': jsonDecode(res.body)['msg'] ?? res.body};
      }
    } catch (e) {
      return {'ok': false, 'msg': e.toString()};
    }
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('role');
    await prefs.remove('name');
    await prefs.remove('userId');
  }
}
