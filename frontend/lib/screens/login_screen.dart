import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../constants.dart';
import '../widgets/modern_button.dart';
import '../widgets/modern_input.dart';
import 'admin_welcome_screen.dart';
import 'supplier_dashboard.dart';
import 'consumer_dashboard.dart';
import 'investor_dashboard.dart';
import 'two_fa_verification_screen.dart';
import 'signup_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;

  Future<void> _login() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please enter both email and password'),
          backgroundColor: kErrorText,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(kBorderRadiusMedium),
          ),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      final data = jsonDecode(response.body);
      print('Login Response: ${response.statusCode} - $data');

      if (response.statusCode == 200) {
        // Check if 2FA is required
        if (data['requiresTwoFACode'] == true) {
          if (mounted) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (_) => TwoFAVerificationScreen(
                  tempToken: data['tempToken'],
                  email: data['user']['email'],
                  userId: data['user']['id'],
                ),
              ),
            );
          }
          return;
        }

        // Check if 2FA setup is required
        if (data['requiresTwoFA'] == true) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Please complete 2FA setup'),
              backgroundColor: kWarning,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(kBorderRadiusMedium),
              ),
            ),
          );
          return;
        }

        // Normal login - token received
        if (data['token'] != null) {
          // Persist token and basic user info for authenticated API calls
          try {
            final prefs = await SharedPreferences.getInstance();
            await prefs.setString('token', data['token']);
            final role = (data['user']?['role'] ?? '').toString();
            await prefs.setString('role', role);
            await prefs.setString('name', data['user']?['email'] ?? '');
            await prefs.setString('user', jsonEncode(data['user'] ?? {}));
            await prefs.setString(
              'userId',
              data['user']?['_id']?.toString() ??
                  data['user']?['id']?.toString() ??
                  '',
            );
          } catch (e) {
            debugPrint('Failed to save auth token: $e');
          }

          final role = data['user']['role'] ?? '';

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Welcome ${data['user']['email']}'),
              backgroundColor: kSuccess,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(kBorderRadiusMedium),
              ),
            ),
          );

          if (role.toLowerCase() == 'admin') {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => AdminWelcomeScreen()),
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
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('${role} dashboard not implemented yet'),
                backgroundColor: kErrorText,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(kBorderRadiusMedium),
                ),
              ),
            );
          }
        }
      } else if (response.statusCode == 403) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(data['msg'] ?? 'Account not approved yet'),
            backgroundColor: kWarning,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(kBorderRadiusMedium),
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(data['msg'] ?? 'Login failed'),
            backgroundColor: kErrorText,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(kBorderRadiusMedium),
            ),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: kErrorText,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(kBorderRadiusMedium),
          ),
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: kSpacingXL,
              vertical: kSpacingXL,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: kSpacingXXL),
                // Header
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: kPrimary,
                        borderRadius: BorderRadius.circular(kBorderRadiusLarge),
                      ),
                      child: const Icon(
                        Icons.business,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    const SizedBox(height: kSpacingXL),
                    const Text(
                      'Welcome Back',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: kTextPrimary,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: kSpacingM),
                    Text(
                      'Sign in to your Ospera account to continue',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: kTextSecondary,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: kSpacingXXL),
                // Email Field
                ModernTextInput(
                  label: 'Email Address',
                  hint: 'you@example.com',
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  prefixIcon: Icons.mail_outline,
                  isRequired: true,
                ),
                const SizedBox(height: kSpacingXL),
                // Password Field
                ModernTextInput(
                  label: 'Password',
                  hint: '••••••••',
                  controller: _passwordController,
                  prefixIcon: Icons.lock_outline,
                  isRequired: true,
                  obscure: true,
                ),
                const SizedBox(height: kSpacingL),
                // Forgot Password Link
                Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    onTap: () {
                      // TODO: Implement forgot password
                    },
                    child: const Text(
                      'Forgot password?',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: kPrimary,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: kSpacingXXL),
                // Login Button
                ModernButton(
                  label: 'Sign In',
                  onPressed: _login,
                  isLoading: _isLoading,
                  isFullWidth: true,
                  height: 56,
                  icon: Icons.arrow_forward,
                ),
                const SizedBox(height: kSpacingXL),
                // Divider
                Row(
                  children: [
                    Expanded(child: Container(height: 1, color: kBorder)),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: kSpacingM),
                      child: Text(
                        'or',
                        style: TextStyle(
                          fontSize: 13,
                          color: kTextTertiary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Expanded(child: Container(height: 1, color: kBorder)),
                  ],
                ),
                const SizedBox(height: kSpacingXL),
                // Sign Up Link
                Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Don\'t have an account? ',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: kTextSecondary,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const SignupScreen(),
                            ),
                          );
                        },
                        child: const Text(
                          'Sign Up',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: kPrimary,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}
