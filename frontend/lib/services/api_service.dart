// lib/services/api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../constants.dart';

class ApiService {
  static Uri _uri(String path) => Uri.parse('$baseUrl$path');

  static Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  static Future<http.Response> _authRequest(
    String method,
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final token = await _getToken();
    final uri = _uri(path);
    final headers = {
      'Content-Type': 'application/json',
      if (token != null) 'x-auth-token': token,
    };

    switch (method.toUpperCase()) {
      case 'GET':
        return http.get(uri, headers: headers);
      case 'POST':
        return http.post(uri, headers: headers, body: jsonEncode(body));
      case 'PUT':
        return http.put(uri, headers: headers, body: jsonEncode(body));
      case 'DELETE':
        return http.delete(uri, headers: headers);
      default:
        throw Exception('Unsupported HTTP method: $method');
    }
  }

  static Future<http.Response> login(String email, String password) async {
    final uri = _uri('/api/auth/login');
    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    return response;
  }

  static Future<Map<String, dynamic>> loginJson(
    String email,
    String password,
  ) async {
    final res = await login(email, password);
    if (res.statusCode == 200 || res.statusCode == 201) {
      return jsonDecode(res.body) as Map<String, dynamic>;
    } else {
      try {
        final body = jsonDecode(res.body);
        throw Exception(body['message'] ?? 'Login failed: ${res.statusCode}');
      } catch (e) {
        throw Exception('Login failed: ${res.statusCode}');
      }
    }
  }

  static Future<Map<String, dynamic>> getCreditStatus() async {
    final response = await _authRequest('GET', '/api/credit/status');
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      final body = jsonDecode(response.body);
      throw Exception(body['msg'] ?? 'Failed to get credit status');
    }
  }

  static Future<Map<String, dynamic>> requestCredit(
    double amount, {
    String? description,
  }) async {
    final response = await _authRequest(
      'POST',
      '/api/credit/request',
      body: {
        'amount': amount,
        if (description != null) 'description': description,
      },
    );
    if (response.statusCode == 201) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      final body = jsonDecode(response.body);
      throw Exception(body['msg'] ?? 'Failed to request credit');
    }
  }

  static Future<List<dynamic>> getCreditTransactions() async {
    final response = await _authRequest('GET', '/api/credit/my-transactions');
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as List<dynamic>;
    } else {
      final body = jsonDecode(response.body);
      throw Exception(body['msg'] ?? 'Failed to get transactions');
    }
  }

  static Future<Map<String, dynamic>> repayCreditTransaction(
    String transactionId,
  ) async {
    final response = await _authRequest(
      'POST',
      '/api/credit/repay/$transactionId',
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      final body = jsonDecode(response.body);
      throw Exception(body['msg'] ?? 'Failed to repay transaction');
    }
  }

  static Future<List<dynamic>> getPendingCreditRequests() async {
    final response = await _authRequest('GET', '/api/credit/pending');
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as List<dynamic>;
    } else {
      final body = jsonDecode(response.body);
      throw Exception(body['msg'] ?? 'Failed to get pending requests');
    }
  }

  static Future<Map<String, dynamic>> approveCreditRequest(
    String requestId,
    String dueDate,
  ) async {
    final response = await _authRequest(
      'POST',
      '/api/credit/approve/$requestId',
      body: {'dueDate': dueDate},
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      final body = jsonDecode(response.body);
      throw Exception(body['msg'] ?? 'Failed to approve request');
    }
  }

  static Future<Map<String, dynamic>> rejectCreditRequest(
    String requestId,
  ) async {
    final response = await _authRequest(
      'POST',
      '/api/credit/reject/$requestId',
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      final body = jsonDecode(response.body);
      throw Exception(body['msg'] ?? 'Failed to reject request');
    }
  }

  static Future<Map<String, dynamic>> getInvestorProfile() async {
    final response = await _authRequest('GET', '/api/investor/me');
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      final body = jsonDecode(response.body);
      throw Exception(body['msg'] ?? 'Failed to load investor profile');
    }
  }

  static Future<List<dynamic>> getInvestorOpportunities() async {
    final response = await _authRequest('GET', '/api/investor/opportunities');
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as List<dynamic>;
    } else {
      final body = jsonDecode(response.body);
      throw Exception(body['msg'] ?? 'Failed to load opportunities');
    }
  }

  static Future<List<dynamic>> getInvestorRecords() async {
    final response = await _authRequest('GET', '/api/investor/records');
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as List<dynamic>;
    } else {
      final body = jsonDecode(response.body);
      throw Exception(body['msg'] ?? 'Failed to load invested records');
    }
  }

  static Future<Map<String, dynamic>> updateInvestorProfile(
    Map<String, dynamic> data,
  ) async {
    final response = await _authRequest(
      'PUT',
      '/api/investor/profile',
      body: data,
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      final body = jsonDecode(response.body);
      throw Exception(body['msg'] ?? 'Failed to update profile');
    }
  }

  static Future<Map<String, dynamic>> acceptInvestorAgreement() async {
    final response = await _authRequest(
      'POST',
      '/api/investor/agreement/accept',
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      final body = jsonDecode(response.body);
      throw Exception(body['msg'] ?? 'Failed to accept agreement');
    }
  }

  static Future<Map<String, dynamic>> acceptInvestorOpportunity(
    String opportunityId,
  ) async {
    final response = await _authRequest(
      'POST',
      '/api/investor/opportunities/$opportunityId/accept',
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      final body = jsonDecode(response.body);
      throw Exception(body['msg'] ?? 'Failed to accept opportunity');
    }
  }

  static Future<Map<String, dynamic>> rejectInvestorOpportunity(
    String opportunityId,
  ) async {
    final response = await _authRequest(
      'POST',
      '/api/investor/opportunities/$opportunityId/reject',
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      final body = jsonDecode(response.body);
      throw Exception(body['msg'] ?? 'Failed to reject opportunity');
    }
  }
}
