import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:ospera_app/constants.dart';
import '../widgets/modern_app_bar.dart';
import '../widgets/modern_button.dart';
import '../widgets/modern_card.dart';

class TwoFASetupScreen extends StatefulWidget {
  final String userId;
  final String email;
  final String qrCode;
  final String secret;

  const TwoFASetupScreen({
    Key? key,
    required this.userId,
    required this.email,
    required this.qrCode,
    required this.secret,
  }) : super(key: key);

  @override
  State<TwoFASetupScreen> createState() => _TwoFASetupScreenState();
}

class _TwoFASetupScreenState extends State<TwoFASetupScreen> {
  final TextEditingController _codeController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;
  List<String>? _backupCodes;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _setupTwoFA() async {
    if (_codeController.text.isEmpty) {
      setState(() => _errorMessage = 'Please enter the 2FA code');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await _post('/auth/setup-2fa', {
        'userId': widget.userId,
        'token': _codeController.text.replaceAll(' ', ''),
      });

      if (response['backupCodes'] != null) {
        setState(() {
          _backupCodes = List<String>.from(response['backupCodes']);
        });
        _showBackupCodesDialog();
      }
    } catch (e) {
      setState(() => _errorMessage = e.toString());
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<Map<String, dynamic>> _post(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    final response = await http.post(
      Uri.parse('http://localhost:5000/api$endpoint'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );
    return jsonDecode(response.body);
  }

  void _showBackupCodesDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(kBorderRadiusLarge),
        ),
        child: Container(
          decoration: BoxDecoration(
            color: kBackground,
            borderRadius: BorderRadius.circular(kBorderRadiusLarge),
          ),
          child: Padding(
            padding: const EdgeInsets.all(kSpacingXL),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: kWarning.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(kBorderRadiusLarge),
                  ),
                  child: const Icon(
                    Icons.warning_amber_rounded,
                    color: kWarning,
                    size: 28,
                  ),
                ),
                const SizedBox(height: kSpacingL),
                const Text(
                  'Save Your Backup Codes',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: kTextPrimary,
                  ),
                ),
                const SizedBox(height: kSpacingM),
                const Text(
                  'Save these codes in a secure location. You can use them to access your account if you lose access to your authenticator app.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: kTextSecondary,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: kSpacingXL),
                ModernCard(
                  backgroundColor: kSurfaceVariant,
                  child: Column(
                    children: _backupCodes!
                        .asMap()
                        .entries
                        .map(
                          (entry) => Padding(
                            padding: EdgeInsets.only(
                              bottom: entry.key < _backupCodes!.length - 1
                                  ? kSpacingM
                                  : 0,
                            ),
                            child: Row(
                              children: [
                                Text(
                                  '${entry.key + 1}.',
                                  style: const TextStyle(
                                    color: kTextSecondary,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(width: kSpacingM),
                                Expanded(
                                  child: Text(
                                    entry.value,
                                    style: const TextStyle(
                                      fontFamily: 'monospace',
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: kTextPrimary,
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
                const SizedBox(height: kSpacingXL),
                Row(
                  children: [
                    Expanded(
                      child: ModernButton(
                        label: 'I Saved Them',
                        onPressed: () {
                          Navigator.pop(context);
                          Navigator.pushNamedAndRemoveUntil(
                            context,
                            '/login',
                            (route) => false,
                          );
                        },
                        variant: ButtonVariant.primary,
                        height: 48,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      appBar: const ModernAppBar(
        title: 'Secure Your Account',
        showBackButton: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(kSpacingXL),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header Icon
              Center(
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [kPrimary, Color(0xFF3B82F6)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(kBorderRadiusXL),
                  ),
                  child: const Icon(
                    Icons.shield_rounded,
                    color: Colors.white,
                    size: 36,
                  ),
                ),
              ),
              const SizedBox(height: kSpacingXL),
              // Title
              Center(
                child: Text(
                  'Two-Factor Authentication',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: kTextPrimary,
                    letterSpacing: -0.5,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: kSpacingM),
              Center(
                child: Text(
                  'Add an extra layer of security to your account',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: kTextSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: kSpacingXXL),
              // Step 1
              _buildStep(
                number: '1',
                title: 'Scan QR Code',
                subtitle:
                    'Open your authenticator app (Google Authenticator, Microsoft Authenticator, Authy, etc.) and scan this QR code.',
                child: Container(
                  padding: const EdgeInsets.all(kSpacingL),
                  decoration: BoxDecoration(
                    color: kSurface,
                    borderRadius: BorderRadius.circular(kBorderRadiusMedium),
                    border: Border.all(color: kSurfaceVariant, width: 1),
                  ),
                  child: Image.network(widget.qrCode, width: 200, height: 200),
                ),
              ),
              const SizedBox(height: kSpacingXXL),
              // Step 2
              _buildStep(
                number: '2',
                title: 'Manual Entry (Backup)',
                subtitle:
                    'If you can\'t scan the QR code, enter this secret key manually:',
                child: ModernCard(
                  backgroundColor: kWarning.withOpacity(0.05),
                  border: Border.all(
                    color: kWarning.withOpacity(0.2),
                    width: 1,
                  ),
                  child: SelectableText(
                    widget.secret,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: kTextPrimary,
                      letterSpacing: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              const SizedBox(height: kSpacingXXL),
              // Step 3
              _buildStep(
                number: '3',
                title: 'Enter Verification Code',
                subtitle: 'Enter the 6-digit code from your authenticator app:',
                child: Column(
                  children: [
                    TextField(
                      controller: _codeController,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 36,
                        letterSpacing: 12,
                        fontWeight: FontWeight.w700,
                        color: kTextPrimary,
                      ),
                      decoration: InputDecoration(
                        hintText: '000000',
                        hintStyle: TextStyle(
                          color: kTextSecondary.withOpacity(0.3),
                          fontSize: 36,
                          letterSpacing: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            kBorderRadiusMedium,
                          ),
                          borderSide: const BorderSide(
                            color: kSurfaceVariant,
                            width: 2,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            kBorderRadiusMedium,
                          ),
                          borderSide: const BorderSide(
                            color: kSurfaceVariant,
                            width: 2,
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
                        counterText: '',
                        filled: true,
                        fillColor: kBackground,
                      ),
                    ),
                    if (_errorMessage != null) ...[
                      const SizedBox(height: kSpacingL),
                      Container(
                        padding: const EdgeInsets.all(kSpacingM),
                        decoration: BoxDecoration(
                          color: kErrorText.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(
                            kBorderRadiusMedium,
                          ),
                          border: Border.all(
                            color: kErrorText.withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.error_outline,
                              color: kErrorText,
                              size: 20,
                            ),
                            const SizedBox(width: kSpacingM),
                            Expanded(
                              child: Text(
                                _errorMessage!,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: kErrorText,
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
              const SizedBox(height: kSpacingXXL),
              // Submit Button
              ModernButton(
                label: 'Verify & Secure Account',
                onPressed: _setupTwoFA,
                isLoading: _isLoading,
                isFullWidth: true,
                height: 56,
                variant: ButtonVariant.primary,
                icon: Icons.shield_rounded,
              ),
              const SizedBox(height: kSpacingL),
              Container(
                padding: const EdgeInsets.all(kSpacingL),
                decoration: BoxDecoration(
                  color: kPrimaryLight,
                  borderRadius: BorderRadius.circular(kBorderRadiusMedium),
                  border: Border.all(
                    color: kPrimary.withOpacity(0.2),
                    width: 1,
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.info_outline, color: kPrimary, size: 20),
                    const SizedBox(width: kSpacingM),
                    Expanded(
                      child: Text(
                        'You\'ll receive backup codes after verification. Save them safely to recover your account if needed.',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: kPrimary.withOpacity(0.8),
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: kSpacingXXL),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStep({
    required String number,
    required String title,
    required String subtitle,
    required Widget child,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: kPrimary,
                borderRadius: BorderRadius.circular(kBorderRadiusLarge),
              ),
              child: Center(
                child: Text(
                  number,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(width: kSpacingM),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: kTextPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: kSpacingM),
        Padding(
          padding: const EdgeInsets.only(left: 48),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: kTextSecondary,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: kSpacingL),
              child,
            ],
          ),
        ),
      ],
    );
  }
}
