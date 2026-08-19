import 'package:flutter/material.dart';
import 'signup_screen.dart';
import 'login_screen.dart';
import '../constants.dart';
import '../widgets/modern_button.dart';
import '../widgets/modern_card.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final roles = [
      {
        'title': 'Admin',
        'subtitle': 'Manage the platform',
        'icon': Icons.admin_panel_settings_outlined,
        'color': Color(0xFF4F46E5),
      },
      {
        'title': 'Supplier',
        'subtitle': 'Sell your products',
        'icon': Icons.factory_outlined,
        'color': Color(0xFF10B981),
      },
      {
        'title': 'Consumer',
        'subtitle': 'Buy products',
        'icon': Icons.shopping_cart_outlined,
        'color': Color(0xFF3B82F6),
      },
      {
        'title': 'Investor',
        'subtitle': 'Invest in deals',
        'icon': Icons.trending_up_outlined,
        'color': Color(0xFFF59E0B),
      },
    ];

    return Scaffold(
      backgroundColor: kBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(kSpacingXL),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: kSpacingL),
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
                      'Choose Your Role',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: kTextPrimary,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: kSpacingM),
                    const Text(
                      'Select the account type that best describes your role',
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
                // Role Cards
                ...roles.map(
                  (role) => Padding(
                    padding: const EdgeInsets.only(bottom: kSpacingL),
                    child: ModernMenuCard(
                      title: role['title'] as String,
                      subtitle: role['subtitle'] as String,
                      icon: role['icon'] as IconData,
                      iconColor: role['color'] as Color,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                SignupScreen(role: role['title'] as String),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: kSpacingXXL),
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
                // Login Button
                ModernButton(
                  label: 'Sign In to Existing Account',
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                    );
                  },
                  variant: ButtonVariant.outline,
                  isFullWidth: true,
                  height: 56,
                  icon: Icons.login,
                ),
                const SizedBox(height: kSpacingL),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
