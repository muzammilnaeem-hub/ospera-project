import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../constants.dart';
import 'supplier_dashboard.dart';
import 'consumer_dashboard.dart';
import 'investor_dashboard.dart';

class TwoFAVerificationScreen extends StatefulWidget {
  final String tempToken;
  final String email;
  final String userId;

  const TwoFAVerificationScreen({
    Key? key,
    required this.tempToken,
    required this.email,
    required this.userId,
  }) : super(key: key);

  @override
  State<TwoFAVerificationScreen> createState() =>
      _TwoFAVerificationScreenState();
}

class _TwoFAVerificationScreenState extends State<TwoFAVerificationScreen> {
  final TextEditingController _codeController = TextEditingController();
  bool _isLoading = false;
  bool _useBackupCode = false;
  String? _errorMessage;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _verifyTwoFA() async {
    if (_codeController.text.isEmpty) {
      setState(() => _errorMessage = 'Please enter the code');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await http.post(
        Uri.parse('${getBaseUrl()}/api/auth/verify-2fa'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'tempToken': widget.tempToken,
          'code': _codeController.text.replaceAll(' ', ''),
          'useBackupCode': _useBackupCode,
        }),
      );

      final data = jsonDecode(response.body);
      print('2FA Response: ${response.statusCode} - $data');

      if (response.statusCode == 200 && data['token'] != null) {
        final role = data['user']['role'] ?? '';
        final token = data['token'];

        // ✅ CRITICAL: Store token in SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', token);
        await prefs.setString('role', role);
        await prefs.setString('name', data['user']['email'] ?? '');
        await prefs.setString(
          'userId',
          data['user']?['_id']?.toString() ??
              data['user']?['id']?.toString() ??
              '',
        );

        print('✅ Token stored in SharedPreferences');

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('2FA verified! Welcome ${data['user']['email']}'),
          ),
        );

        if (role.toLowerCase() == 'admin') {
          Navigator.pushNamedAndRemoveUntil(
            context,
            '/admin',
            (route) => false,
          );
        } else if (role.toLowerCase() == 'supplier') {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) => SupplierDashboard(userData: data['user']),
            ),
          );
        } else if (role.toLowerCase() == 'consumer') {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) => ConsumerDashboard(userData: data['user']),
            ),
          );
        } else if (role.toLowerCase() == 'investor') {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) => InvestorDashboard(userData: data['user']),
            ),
          );
        }
      } else {
        setState(() => _errorMessage = data['msg'] ?? 'Verification failed');
      }
    } catch (e) {
      setState(() => _errorMessage = e.toString());
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      appBar: AppBar(
        title: const Text('Two-Factor Authentication'),
        backgroundColor: kGradientStart,
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Icon(Icons.verified_user, size: 64, color: kGradientStart),
            const SizedBox(height: 16),
            const Text(
              'Verify Your Identity',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: kTextPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Email: ${widget.email}',
              style: const TextStyle(color: kTextSecondary, fontSize: 14),
            ),
            const SizedBox(height: 24),
            if (!_useBackupCode) ...[
              const Text(
                'Enter the 6-digit code from your authenticator app',
                textAlign: TextAlign.center,
                style: TextStyle(color: kTextSecondary),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _codeController,
                keyboardType: TextInputType.number,
                maxLength: 6,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 32,
                  letterSpacing: 8,
                  fontWeight: FontWeight.bold,
                  color: kTextPrimary,
                ),
                decoration: InputDecoration(
                  hintText: '000000',
                  hintStyle: TextStyle(color: kTextSecondary.withOpacity(0.3)),
                  border: const OutlineInputBorder(
                    borderSide: BorderSide(color: kGradientStart),
                  ),
                  enabledBorder: const OutlineInputBorder(
                    borderSide: BorderSide(color: kGradientStart),
                  ),
                  focusedBorder: const OutlineInputBorder(
                    borderSide: BorderSide(color: kGradientEnd, width: 2),
                  ),
                ),
              ),
            ] else ...[
              const Text(
                'Enter one of your backup codes',
                textAlign: TextAlign.center,
                style: TextStyle(color: kTextSecondary),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _codeController,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  letterSpacing: 2,
                  fontWeight: FontWeight.bold,
                  color: kTextPrimary,
                ),
                decoration: InputDecoration(
                  hintText: 'XXXXXXXX',
                  hintStyle: TextStyle(color: kTextSecondary.withOpacity(0.3)),
                  border: const OutlineInputBorder(
                    borderSide: BorderSide(color: kGradientStart),
                  ),
                  enabledBorder: const OutlineInputBorder(
                    borderSide: BorderSide(color: kGradientStart),
                  ),
                  focusedBorder: const OutlineInputBorder(
                    borderSide: BorderSide(color: kGradientEnd, width: 2),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            TextButton(
              onPressed: () {
                setState(() {
                  _useBackupCode = !_useBackupCode;
                  _codeController.clear();
                  _errorMessage = null;
                });
              },
              child: Text(
                _useBackupCode
                    ? 'Use authenticator app instead'
                    : 'Use backup code instead',
                style: const TextStyle(color: kGradientEnd, fontSize: 14),
              ),
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red),
                ),
                child: Text(
                  _errorMessage!,
                  style: const TextStyle(color: Colors.red),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _verifyTwoFA,
                style: ElevatedButton.styleFrom(
                  backgroundColor: kGradientStart,
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                    : const Text(
                        'Verify',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
