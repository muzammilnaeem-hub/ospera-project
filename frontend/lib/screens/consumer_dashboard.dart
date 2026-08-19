import 'package:flutter/material.dart';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../constants.dart';
import '../widgets/modern_app_bar.dart';
import '../widgets/modern_card.dart';
import '../services/auth_service.dart';
import 'send_message_to_admin_screen.dart';
import 'my_messages_screen.dart';

class ConsumerDashboard extends StatefulWidget {
  final Map<String, dynamic>? userData;

  const ConsumerDashboard({Key? key, this.userData}) : super(key: key);

  @override
  State<ConsumerDashboard> createState() => _ConsumerDashboardState();
}

class _ConsumerDashboardState extends State<ConsumerDashboard> {
  int _unreadReplyCount = 0;
  late Timer _replyCheckTimer;

  @override
  void initState() {
    super.initState();
    _checkUnreadReplies();
    _replyCheckTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      _checkUnreadReplies();
    });
  }

  Future<void> _checkUnreadReplies() async {
    try {
      final token = await AuthService.getToken();
      final response = await http.get(
        Uri.parse('${getBaseUrl()}/api/messages/my-messages'),
        headers: {
          'x-auth-token': token ?? '',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final messages = List<Map<String, dynamic>>.from(
          data['messages'] ?? [],
        );

        int unreadCount = 0;
        for (var msg in messages) {
          final replies = msg['replies'] as List?;
          if (replies != null && replies.isNotEmpty) {
            final readAt = msg['readAt'];
            if (readAt == null) {
              unreadCount += replies.length;
            }
          }
        }

        setState(() {
          _unreadReplyCount = unreadCount;
        });
      }
    } catch (e) {
      print('Error checking unread replies: $e');
    }
  }

  Future<void> _logout() async {
    await AuthService.logout();
    if (mounted) {
      Navigator.of(context).pushReplacementNamed('/');
    }
  }

  @override
  void dispose() {
    _replyCheckTimer.cancel();
    super.dispose();
  }

  void _openMessageScreen() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const SendMessageToAdminScreen()));
  }

  void _openMyMessages() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const MyMessagesScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final String consumerName = widget.userData?['businessName'] ?? 'Consumer';
    final String email = widget.userData?['email'] ?? '';

    return Scaffold(
      backgroundColor: kBackground,
      appBar: ModernAppBar(
        title: 'Consumer Portal',
        showBackButton: false,
        actions: [
          // Messages button
          Padding(
            padding: const EdgeInsets.only(right: kSpacingM),
            child: Stack(
              children: [
                GestureDetector(
                  onTap: _openMyMessages,
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: kSurfaceVariant,
                      borderRadius: BorderRadius.circular(kBorderRadiusMedium),
                    ),
                    child: const Icon(
                      Icons.inbox_outlined,
                      color: kTextPrimary,
                      size: 20,
                    ),
                  ),
                ),
                if (_unreadReplyCount > 0)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: kErrorText,
                        borderRadius: BorderRadius.circular(kBorderRadiusSmall),
                      ),
                      child: Center(
                        child: Text(
                          _unreadReplyCount.toString(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          // Logout button
          Padding(
            padding: const EdgeInsets.only(right: kSpacingM),
            child: GestureDetector(
              onTap: _logout,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: kSurfaceVariant,
                  borderRadius: BorderRadius.circular(kBorderRadiusMedium),
                ),
                child: const Icon(
                  Icons.logout_outlined,
                  color: kErrorText,
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(kSpacingXL),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome Card
              ModernCard(
                backgroundColor: kPrimaryLight,
                border: Border.all(color: kPrimary.withOpacity(0.2), width: 1),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: kPrimary,
                            borderRadius: BorderRadius.circular(
                              kBorderRadiusLarge,
                            ),
                          ),
                          child: const Icon(
                            Icons.shopping_bag_outlined,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: kSpacingL),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Welcome, $consumerName',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: kTextPrimary,
                                ),
                              ),
                              const SizedBox(height: kSpacingXS),
                              Text(
                                email,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: kTextSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: kSpacingXXL),
              // Section Title
              const Text(
                'Quick Actions',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: kTextPrimary,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: kSpacingL),
              // Feature Cards
              ModernMenuCard(
                title: 'Browse Products',
                subtitle: 'View available products from suppliers',
                icon: Icons.shopping_bag_outlined,
                iconColor: kPrimary,
                onTap: () => Navigator.of(context).pushNamed('/product-list'),
              ),
              const SizedBox(height: kSpacingL),
              ModernMenuCard(
                title: 'Send RFQ',
                subtitle: 'Request quotes from suppliers',
                icon: Icons.mail_outline,
                iconColor: Color(0xFF3B82F6),
                onTap: () => Navigator.of(context).pushNamed('/send-rfq'),
              ),
              const SizedBox(height: kSpacingL),
              ModernMenuCard(
                title: 'My Orders',
                subtitle: 'Track your orders and history',
                icon: Icons.receipt_outlined,
                iconColor: Color(0xFFF59E0B),
                onTap: () => Navigator.of(context).pushNamed('/ongoing-deals'),
              ),
              const SizedBox(height: kSpacingL),
              ModernMenuCard(
                title: 'Credit Transactions',
                subtitle: 'View credit history and repay loans',
                icon: Icons.account_balance_wallet_outlined,
                iconColor: Color(0xFF10B981),
                onTap: () =>
                    Navigator.of(context).pushNamed('/credit-transactions'),
              ),
              const SizedBox(height: kSpacingL),
              ModernMenuCard(
                title: 'Request Credit',
                subtitle: 'Apply for credit to fund purchases',
                icon: Icons.add_circle_outline,
                iconColor: Color(0xFF8B5CF6),
                onTap: () => Navigator.of(context).pushNamed('/credit-request'),
              ),
              const SizedBox(height: kSpacingL),
              ModernMenuCard(
                title: 'Message Support',
                subtitle: 'Send messages to our support team',
                icon: Icons.mail_outline,
                iconColor: Color(0xFFEC4899),
                onTap: _openMessageScreen,
              ),
              const SizedBox(height: kSpacingXXL),
            ],
          ),
        ),
      ),
    );
  }
}
