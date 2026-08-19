import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import '../constants.dart';
import '../services/auth_service.dart';
import 'admin_supplier_list.dart';
import 'admin_investor_list.dart';
import 'admin_consumer_list.dart';
import 'admin_pending_requests.dart';
import 'admin_message_center_screen.dart';
import 'admin_rfq_workflow_screen.dart';

class AdminWelcomeScreen extends StatefulWidget {
  const AdminWelcomeScreen({super.key});

  @override
  State<AdminWelcomeScreen> createState() => _AdminWelcomeScreenState();
}

class _AdminWelcomeScreenState extends State<AdminWelcomeScreen> {
  int _unreadMessageCount = 0;
  late Timer _messageCheckTimer;

  @override
  void initState() {
    super.initState();
    _checkUnreadMessages();
    // Check for new messages every 10 seconds
    _messageCheckTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      _checkUnreadMessages();
    });
  }

  Future<void> _checkUnreadMessages() async {
    try {
      final token = await AuthService.getToken();
      final response = await http.get(
        Uri.parse('${getBaseUrl()}/api/messages/admin/unread-count'),
        headers: {
          'x-auth-token': token ?? '',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _unreadMessageCount = data['unreadCount'] ?? 0;
        });
      }
    } catch (e) {
      print('Error checking unread messages: $e');
    }
  }

  Future<void> _logout() async {
    await AuthService.logout();
    if (mounted) {
      Navigator.of(context).pushReplacementNamed('/');
    }
  }

  void _navigateTo(Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  @override
  void dispose() {
    _messageCheckTimer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'OSPERA Admin',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        backgroundColor: kGradientStart,
        elevation: 0,
        actions: [
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.mail_outline, color: Colors.white),
                onPressed: () {
                  _navigateTo(const AdminMessageCenterScreen());
                },
              ),
              if (_unreadMessageCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.redAccent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _unreadMessageCount.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Center(
              child: GestureDetector(
                onTap: _logout,
                child: const Text(
                  'Logout',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [kGradientStart.withOpacity(0.1), Colors.white],
          ),
        ),
        child: Column(
          children: [
            // Welcome Message
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 30.0),
              child: Text(
                'Welcome to OSPERA Admin',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: kGradientStart,
                ),
                textAlign: TextAlign.center,
              ),
            ),

            // Admin Buttons
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _buildAdminButton(
                              context,
                              'Supplier',
                              Icons.business,
                              Colors.blue,
                              () => _navigateTo(const AdminSupplierList()),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildAdminButton(
                              context,
                              'Investor',
                              Icons.trending_up,
                              Colors.green,
                              () => _navigateTo(const AdminInvestorList()),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _buildAdminButton(
                              context,
                              'Consumer',
                              Icons.shopping_cart,
                              Colors.orange,
                              () => _navigateTo(const AdminConsumerList()),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildAdminButton(
                              context,
                              'Pending\nRequest',
                              Icons.pending_actions,
                              Colors.purple,
                              () => _navigateTo(const AdminPendingRequests()),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _buildAdminButton(
                        context,
                        'RFQ Workflow',
                        Icons.assignment_turned_in,
                        Colors.indigo,
                        () => _navigateTo(const AdminRFQWorkflowScreen()),
                      ),
                      const SizedBox(height: 16),
                      _buildAdminButton(
                        context,
                        'Credit Requests',
                        Icons.credit_card,
                        Colors.teal,
                        () => Navigator.of(
                          context,
                        ).pushNamed('/admin/credit-requests'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdminButton(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    VoidCallback onPressed,
  ) {
    return GestureDetector(
      onTap: onPressed,
      child: Card(
        elevation: 8,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [color, color.withOpacity(0.7)],
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 48, color: Colors.white),
              const SizedBox(height: 16),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
