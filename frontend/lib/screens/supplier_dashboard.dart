import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import '../constants.dart';
import '../services/auth_service.dart';
import 'supplier_home.dart';
import 'supplier_view_products.dart';
import 'supplier_add_products.dart';
import 'supplier_view_rfqs.dart';
import 'supplier_orders.dart';
import 'supplier_track_orders.dart';
import 'supplier_admin_chat.dart';
import 'send_message_to_admin_screen.dart';
import 'my_messages_screen.dart';

class SupplierDashboard extends StatefulWidget {
  final Map<String, dynamic>? userData;

  const SupplierDashboard({Key? key, this.userData}) : super(key: key);

  @override
  State<SupplierDashboard> createState() => _SupplierDashboardState();
}

class _SupplierDashboardState extends State<SupplierDashboard> {
  int _selectedIndex = 0;
  bool _isFrozen = false;
  String _adminEmail = '';
  int _unreadReplyCount = 0;
  late Timer _replyCheckTimer;

  late List<Widget> _screens;

  // Shared products list
  final List<Map<String, dynamic>> _products = [
    {
      'id': '1',
      'name': 'Coconut Oil',
      'origin': 'Sri Lanka',
      'quantity': '190 kg drum',
      'image': null,
    },
    {
      'id': '2',
      'name': 'Vegetable Oil',
      'origin': 'Malaysia',
      'quantity': '200 kg drum',
      'image': null,
    },
    {
      'id': '3',
      'name': 'Palm Oil',
      'origin': 'Indonesia',
      'quantity': '250 kg drum',
      'image': null,
    },
  ];

  @override
  void initState() {
    super.initState();
    _screens = [
      const SupplierHome(),
      SupplierViewProducts(products: _products),
      SupplierAddProducts(onProductAdded: _addProduct, products: _products),
      const SupplierViewRFQs(),
      const SupplierOrders(),
      const SupplierTrackOrders(),
    ];
    _checkFrozenStatus();
    _checkUnreadReplies();
    // Check for new replies every 10 seconds
    _replyCheckTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      _checkUnreadReplies();
    });
  }

  Future<void> _checkFrozenStatus() async {
    try {
      final token = await AuthService.getToken();
      final response = await http.get(
        Uri.parse('${getBaseUrl()}/api/supplier/frozen/status'),
        headers: {
          'x-auth-token': token ?? '',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _isFrozen = data['frozen'] ?? false;
          _adminEmail = data['adminEmail'] ?? 'admin@ospera.com';
        });
      }
    } catch (e) {
      print('Error checking frozen status: $e');
    }
  }

  void _addProduct(Map<String, dynamic> product) {
    setState(() {
      product['id'] = (_products.length + 1).toString();
      _products.add(product);
    });
  }

  void _onNavItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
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

        // Count unread replies (messages with replies that haven't been read)
        int unreadCount = 0;
        for (var msg in messages) {
          final replies = msg['replies'] as List?;
          if (replies != null && replies.isNotEmpty) {
            // If message has replies, consider it as unread if readAt is null or after replies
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

  void _openChat() {
    final userId = widget.userData?['id'] ?? '';
    final userName = widget.userData?['businessName'] ?? 'Supplier';

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            SupplierAdminChat(supplierId: userId, supplierName: userName),
      ),
    );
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
    if (_isFrozen) {
      return Scaffold(
        appBar: AppBar(
          title: const Text(
            'OSPERA - Supplier Portal',
            style: TextStyle(color: kTextPrimary),
          ),
          backgroundColor: kBackground,
          elevation: 0,
        ),
        backgroundColor: kBackground,
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Card(
              elevation: 8,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              color: kNeutralDivider,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.redAccent, width: 2),
                ),
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.lock_outline, size: 80, color: Colors.redAccent),
                    const SizedBox(height: 24),
                    const Text(
                      'Account Frozen',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.redAccent,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Your account has been frozen by our admin.',
                      style: TextStyle(fontSize: 16, color: kTextPrimary),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: kBackground,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: kGradientStart),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'Contact Admin',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: kGradientStart,
                            ),
                          ),
                          const SizedBox(height: 8),
                          GestureDetector(
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Email copied: $_adminEmail'),
                                ),
                              );
                            },
                            child: Text(
                              _adminEmail,
                              style: const TextStyle(
                                fontSize: 14,
                                color: kAccentHighlight,
                                decoration: TextDecoration.underline,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _logout,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kGradientStart,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 12,
                        ),
                      ),
                      child: const Text(
                        'Log Out',
                        style: TextStyle(color: kTextPrimary),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'OSPERA - Supplier Portal',
          style: TextStyle(color: kTextPrimary),
        ),
        backgroundColor: kBackground,
        elevation: 0,
        actions: [
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.inbox, color: kTextPrimary),
                onPressed: _openMyMessages,
                tooltip: 'View Messages',
              ),
              if (_unreadReplyCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _unreadReplyCount.toString(),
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
          IconButton(
            icon: const Icon(Icons.mail_outline, color: kTextPrimary),
            onPressed: _openMessageScreen,
            tooltip: 'Message Admin',
          ),
          IconButton(
            icon: const Icon(Icons.chat, color: kTextPrimary),
            onPressed: _openChat,
            tooltip: 'Chat with Admin',
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: kTextPrimary),
            onPressed: _logout,
          ),
        ],
      ),
      backgroundColor: kBackground,
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onNavItemTapped,
        type: BottomNavigationBarType.fixed,
        backgroundColor: kNeutralDivider,
        selectedItemColor: kGradientStart,
        unselectedItemColor: kTextSecondary,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_bag),
            label: 'View Products',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_box),
            label: 'Add Products',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.request_quote),
            label: 'RFQs',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.receipt), label: 'Orders'),
          BottomNavigationBarItem(
            icon: Icon(Icons.local_shipping),
            label: 'Track Order',
          ),
        ],
      ),
    );
  }
}
