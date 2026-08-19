import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../constants.dart';
import '../services/auth_service.dart';
import 'admin_kyc_details.dart';

class AdminPendingRequests extends StatefulWidget {
  const AdminPendingRequests({super.key});

  @override
  State<AdminPendingRequests> createState() => _AdminPendingRequestsState();
}

class _AdminPendingRequestsState extends State<AdminPendingRequests>
    with TickerProviderStateMixin {
  late TabController _tabController;
  Map<String, List<dynamic>> pendingByRole = {
    'supplier': [],
    'consumer': [],
    'investor': [],
  };
  bool loading = false;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    fetchAllPendingRequests();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> fetchAllPendingRequests() async {
    setState(() {
      loading = true;
      errorMessage = null;
    });

    try {
      final token = await AuthService.getToken();
      final base = getBaseUrl();

      // Debug: Check if token exists
      if (token == null || token.isEmpty) {
        setState(() {
          errorMessage =
              'Error: No authentication token found. Please login again.';
        });
        return;
      }

      print('Debug: Token exists: ${token.substring(0, 20)}...');
      print('Debug: Base URL: $base');

      // Fetch pending suppliers
      final suppliersRes = await http.get(
        Uri.parse('$base/api/admin/pending/suppliers'),
        headers: {'x-auth-token': token, 'Content-Type': 'application/json'},
      );

      // Fetch pending consumers
      final consumersRes = await http.get(
        Uri.parse('$base/api/admin/pending/consumers'),
        headers: {'x-auth-token': token, 'Content-Type': 'application/json'},
      );

      // Fetch pending investors
      final investorsRes = await http.get(
        Uri.parse('$base/api/admin/pending/investors'),
        headers: {'x-auth-token': token, 'Content-Type': 'application/json'},
      );

      print('Suppliers status: ${suppliersRes.statusCode}');
      print('Consumers status: ${consumersRes.statusCode}');
      print('Investors status: ${investorsRes.statusCode}');

      setState(() {
        if (suppliersRes.statusCode == 200) {
          pendingByRole['supplier'] = jsonDecode(suppliersRes.body);
        } else if (suppliersRes.statusCode == 401) {
          errorMessage =
              'Session expired - Please login again (Suppliers: 401)';
        }

        if (consumersRes.statusCode == 200) {
          pendingByRole['consumer'] = jsonDecode(consumersRes.body);
        } else if (consumersRes.statusCode == 401) {
          errorMessage =
              'Session expired - Please login again (Consumers: 401)';
        }

        if (investorsRes.statusCode == 200) {
          pendingByRole['investor'] = jsonDecode(investorsRes.body);
        } else if (investorsRes.statusCode == 401) {
          errorMessage =
              'Session expired - Please login again (Investors: 401)';
        }

        if (suppliersRes.statusCode != 200 ||
            consumersRes.statusCode != 200 ||
            investorsRes.statusCode != 200) {
          if (errorMessage == null) {
            errorMessage =
                'Failed to fetch pending requests (Suppliers: ${suppliersRes.statusCode}, Consumers: ${consumersRes.statusCode}, Investors: ${investorsRes.statusCode})';
          }
        }
      });
    } catch (e) {
      setState(() {
        errorMessage = 'Error: ${e.toString()}';
      });
      print('Error fetching pending requests: $e');
    } finally {
      setState(() => loading = false);
    }
  }

  void _viewKYCDetails(Map<String, dynamic> user) {
    Navigator.of(context)
        .push(
          MaterialPageRoute(builder: (_) => AdminKYCDetails(userData: user)),
        )
        .then((_) {
          // Refresh when coming back
          fetchAllPendingRequests();
        });
  }

  Widget _buildPendingList(String role) {
    final pendingUsers = pendingByRole[role] ?? [];

    if (pendingUsers.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.check_circle,
              size: 80,
              color: Colors.green.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            const Text(
              'No Pending Requests',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            Text(
              'All ${role}s have been processed',
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: fetchAllPendingRequests,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: pendingUsers.length,
        itemBuilder: (context, index) {
          final user = pendingUsers[index];
          return Card(
            elevation: 4,
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: CircleAvatar(
                backgroundColor: kGradientStart,
                child: Text(
                  (user['authorizedPerson'] ??
                          user['firstName'] ??
                          user['businessName'] ??
                          'U')[0]
                      .toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              title: Text(
                user['businessName'] ??
                    user['firstName'] ??
                    'Unknown ${role.toUpperCase()}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  Text(
                    'Contact: ${user['authorizedPerson'] ?? user['firstName'] ?? 'N/A'}',
                    style: const TextStyle(color: Colors.grey),
                  ),
                  Text(
                    'Email: ${user['email'] ?? 'N/A'}',
                    style: const TextStyle(color: Colors.grey),
                  ),
                  Text(
                    'Phone: ${user['contact'] ?? user['phoneNumber'] ?? 'N/A'}',
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
              trailing: ElevatedButton(
                onPressed: () => _viewKYCDetails(user),
                style: ElevatedButton.styleFrom(
                  backgroundColor: kGradientStart,
                ),
                child: const Text('View KYC'),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pending Requests'),
        backgroundColor: kGradientStart,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.business), text: 'Suppliers Pending'),
            Tab(icon: Icon(Icons.shopping_cart), text: 'Consumers Pending'),
            Tab(icon: Icon(Icons.trending_up), text: 'Investors Pending'),
          ],
        ),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    errorMessage ?? '',
                    style: const TextStyle(color: Colors.red, fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: fetchAllPendingRequests,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            )
          : TabBarView(
              controller: _tabController,
              children: [
                _buildPendingList('supplier'),
                _buildPendingList('consumer'),
                _buildPendingList('investor'),
              ],
            ),
    );
  }
}
