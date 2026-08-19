import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../constants.dart';
import '../widgets/modern_button.dart';
import '../widgets/modern_input.dart';
import '../widgets/modern_app_bar.dart';
import 'two_fa_setup_screen.dart';

class SignupScreen extends StatefulWidget {
  final String? role;
  const SignupScreen({super.key, this.role});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, TextEditingController> _controllers = {};
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;
  String? _selectedRole;

  @override
  void initState() {
    super.initState();
    _selectedRole = widget.role;
    _initializeControllers();
  }

  void _initializeControllers() {
    final List<String> fieldKeys = [];

    if (_selectedRole == 'Admin') {
      fieldKeys.addAll(['name', 'email', 'password', 'confirmPassword']);
    } else if (_selectedRole == 'Supplier' || _selectedRole == 'Consumer') {
      fieldKeys.addAll([
        'businessName',
        'personName',
        'primary',
        'ntnStn',
        'location',
        'secondary',
        'email',
        'cnic',
        'password',
        'confirmPassword',
      ]);
    } else if (_selectedRole == 'Investor') {
      fieldKeys.addAll([
        'personName',
        'email',
        'contact',
        'secondary',
        'ntnStn',
        'investment',
        'monthlyBusiness',
        'password',
        'confirmPassword',
      ]);
    }

    _controllers.clear();
    for (var key in fieldKeys) {
      _controllers[key] = TextEditingController();
    }
  }

  @override
  void dispose() {
    _controllers.forEach((_, controller) => controller.dispose());
    super.dispose();
  }

  Future<void> _submitSignup() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      // Build request body
      Map<String, dynamic> body = {};
      _controllers.forEach((key, controller) {
        if (controller.text.isNotEmpty) body[key] = controller.text.trim();
      });
      body['role'] = _selectedRole?.toLowerCase() ?? 'consumer';

      final response = await http.post(
        Uri.parse('$baseUrl/api/auth/signup'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      print('STATUS CODE: ${response.statusCode}');
      print('BODY: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        // Check if 2FA setup is required
        if (data['requiresTwoFA'] == true && data['twoFASetup'] != null) {
          if (mounted) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (_) => TwoFASetupScreen(
                  userId: data['user']['id'],
                  email: data['user']['email'],
                  qrCode: data['twoFASetup']['qrCode'],
                  secret: data['twoFASetup']['secret'],
                ),
              ),
            );
          }
        } else if (_selectedRole?.toLowerCase() == 'admin') {
          Navigator.pushNamedAndRemoveUntil(
            context,
            '/admin',
            (route) => false,
          );
        } else {
          if (mounted) {
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (_) => Dialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(kBorderRadiusLarge),
                ),
                elevation: 0,
                backgroundColor: Colors.transparent,
                child: Container(
                  decoration: BoxDecoration(
                    color: kSurface,
                    borderRadius: BorderRadius.circular(kBorderRadiusLarge),
                    boxShadow: [kShadowLarge],
                  ),
                  padding: const EdgeInsets.all(kSpacingXL),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: kSuccess.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(
                            kBorderRadiusLarge,
                          ),
                        ),
                        child: const Icon(
                          Icons.check_circle,
                          color: kSuccess,
                          size: 32,
                        ),
                      ),
                      const SizedBox(height: kSpacingL),
                      const Text(
                        'Signup Request Sent',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: kTextPrimary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: kSpacingM),
                      Text(
                        data['msg'] ??
                            'Your signup request has been sent for admin approval. You will be notified once your account is approved.',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: kTextSecondary,
                          height: 1.5,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: kSpacingXL),
                      ModernButton(
                        label: 'Return to Login',
                        onPressed: () {
                          Navigator.pop(context);
                          Navigator.pop(context);
                        },
                        isFullWidth: true,
                      ),
                    ],
                  ),
                ),
              ),
            );
          }
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(data['msg'] ?? 'Signup failed'),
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
    final List<Map<String, dynamic>> fields = [];

    if (_selectedRole == 'Admin') {
      fields.addAll([
        {'label': 'Full Name', 'key': 'name', 'icon': Icons.person_outline},
        {'label': 'Email', 'key': 'email', 'icon': Icons.mail_outline},
        {'label': 'Password', 'key': 'password', 'icon': Icons.lock_outline},
        {
          'label': 'Confirm Password',
          'key': 'confirmPassword',
          'icon': Icons.lock_outline,
        },
      ]);
    } else if (_selectedRole == 'Supplier' || _selectedRole == 'Consumer') {
      fields.addAll([
        {
          'label': 'Business Name',
          'key': 'businessName',
          'icon': Icons.business_outlined,
        },
        {
          'label': 'Authorized Person Name',
          'key': 'personName',
          'icon': Icons.person_outline,
        },
        {
          'label': 'Primary Contact',
          'key': 'primary',
          'icon': Icons.phone_outlined,
        },
        {'label': 'NTN / STN', 'key': 'ntnStn', 'icon': Icons.badge_outlined},
        {
          'label': 'Factory / Location',
          'key': 'location',
          'icon': Icons.location_on_outlined,
        },
        {
          'label': 'Secondary Contact',
          'key': 'secondary',
          'icon': Icons.phone_outlined,
        },
        {'label': 'Email', 'key': 'email', 'icon': Icons.mail_outline},
        {
          'label': 'CNIC Number',
          'key': 'cnic',
          'icon': Icons.credit_card_outlined,
        },
        {'label': 'Password', 'key': 'password', 'icon': Icons.lock_outline},
        {
          'label': 'Confirm Password',
          'key': 'confirmPassword',
          'icon': Icons.lock_outline,
        },
      ]);
    } else if (_selectedRole == 'Investor') {
      fields.addAll([
        {
          'label': 'Authorized Person Name',
          'key': 'personName',
          'icon': Icons.person_outline,
        },
        {'label': 'Email', 'key': 'email', 'icon': Icons.mail_outline},
        {'label': 'Contact', 'key': 'contact', 'icon': Icons.phone_outlined},
        {
          'label': 'Secondary Contact',
          'key': 'secondary',
          'icon': Icons.phone_outlined,
        },
        {'label': 'NTN / STN', 'key': 'ntnStn', 'icon': Icons.badge_outlined},
        {
          'label': 'Investment Capacity',
          'key': 'investment',
          'icon': Icons.trending_up_outlined,
        },
        {
          'label': 'Monthly Business',
          'key': 'monthlyBusiness',
          'icon': Icons.business_center_outlined,
        },
        {'label': 'Password', 'key': 'password', 'icon': Icons.lock_outline},
        {
          'label': 'Confirm Password',
          'key': 'confirmPassword',
          'icon': Icons.lock_outline,
        },
      ]);
    }

    return Scaffold(
      backgroundColor: kBackground,
      appBar: ModernAppBar(
        title: _selectedRole != null
            ? 'Create $_selectedRole Account'
            : 'Sign Up',
        showBackButton: true,
        onBackPressed: () => Navigator.pop(context),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(kSpacingXL),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_selectedRole == null) ...[
                  const Text(
                    'Select Account Type',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: kTextPrimary,
                    ),
                  ),
                  const SizedBox(height: kSpacingM),
                  const Text(
                    'Choose the type of account you want to create',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: kTextSecondary,
                    ),
                  ),
                  const SizedBox(height: kSpacingXL),
                  ...['Admin', 'Supplier', 'Consumer', 'Investor'].map(
                    (role) => Padding(
                      padding: const EdgeInsets.only(bottom: kSpacingL),
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedRole = role;
                            _initializeControllers();
                          });
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: kSurface,
                            borderRadius: BorderRadius.circular(
                              kBorderRadiusMedium,
                            ),
                            border: Border.all(color: kBorder, width: 1.5),
                            boxShadow: [kShadowSmall],
                          ),
                          padding: const EdgeInsets.all(kSpacingL),
                          child: Row(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: kPrimary.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(
                                    kBorderRadiusMedium,
                                  ),
                                ),
                                child: Icon(
                                  role == 'Admin'
                                      ? Icons.admin_panel_settings_outlined
                                      : role == 'Supplier'
                                      ? Icons.factory_outlined
                                      : role == 'Consumer'
                                      ? Icons.shopping_cart_outlined
                                      : Icons.trending_up_outlined,
                                  color: kPrimary,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: kSpacingL),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '$role Account',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: kTextPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: kSpacingXS),
                                    Text(
                                      role == 'Admin'
                                          ? 'Manage the platform'
                                          : role == 'Supplier'
                                          ? 'Sell products'
                                          : role == 'Consumer'
                                          ? 'Buy products'
                                          : 'Invest in deals',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: kTextSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.arrow_forward_ios,
                                color: kTextTertiary,
                                size: 16,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ] else ...[
                  // Form fields
                  ...fields.map((field) {
                    final key = field['key'];
                    final label = field['label'];
                    final icon = field['icon'];
                    final isPassword =
                        key == 'password' || key == 'confirmPassword';

                    return Padding(
                      padding: const EdgeInsets.only(bottom: kSpacingXL),
                      child: isPassword
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                RichText(
                                  text: TextSpan(
                                    children: [
                                      TextSpan(
                                        text: label,
                                        style: const TextStyle(
                                          color: kTextPrimary,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const TextSpan(
                                        text: ' *',
                                        style: TextStyle(
                                          color: kErrorText,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: kSpacingM),
                                TextField(
                                  controller: _controllers[key]!,
                                  obscureText:
                                      (key == 'password' && _obscurePassword) ||
                                      (key == 'confirmPassword' &&
                                          _obscureConfirmPassword),
                                  style: const TextStyle(
                                    color: kTextPrimary,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: '••••••••',
                                    hintStyle: const TextStyle(
                                      color: kTextTertiary,
                                      fontSize: 15,
                                    ),
                                    prefixIcon: Icon(
                                      icon,
                                      color: kTextSecondary,
                                      size: 20,
                                    ),
                                    suffixIcon: GestureDetector(
                                      onTap: () => setState(() {
                                        if (key == 'password') {
                                          _obscurePassword = !_obscurePassword;
                                        } else if (key == 'confirmPassword') {
                                          _obscureConfirmPassword =
                                              !_obscureConfirmPassword;
                                        }
                                      }),
                                      child: Icon(
                                        (key == 'password' &&
                                                    _obscurePassword) ||
                                                (key == 'confirmPassword' &&
                                                    _obscureConfirmPassword)
                                            ? Icons.visibility_off_outlined
                                            : Icons.visibility_outlined,
                                        color: kTextSecondary,
                                        size: 20,
                                      ),
                                    ),
                                    filled: true,
                                    fillColor: kSurface,
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                        kBorderRadiusMedium,
                                      ),
                                      borderSide: const BorderSide(
                                        color: kBorder,
                                        width: 1.5,
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                        kBorderRadiusMedium,
                                      ),
                                      borderSide: const BorderSide(
                                        color: kPrimary,
                                        width: 2,
                                      ),
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: kSpacingL,
                                      vertical: kSpacingM,
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : ModernTextInput(
                              label: label,
                              controller: _controllers[key]!,
                              prefixIcon: icon,
                              isRequired: true,
                            ),
                    );
                  }),
                  const SizedBox(height: kSpacingXL),
                  ModernButton(
                    label: 'Create Account',
                    onPressed: _submitSignup,
                    isLoading: _isLoading,
                    isFullWidth: true,
                    height: 56,
                    icon: Icons.check_circle_outline,
                  ),
                  const SizedBox(height: kSpacingXL),
                  Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'Already have an account? ',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: kTextSecondary,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: const Text(
                            'Sign In',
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
