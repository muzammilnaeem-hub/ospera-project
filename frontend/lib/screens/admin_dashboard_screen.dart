import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../constants.dart';
import '../services/auth_service.dart';
import '../widgets/dashboard_card.dart';
import 'consumer_priority_ranking_screen.dart';
import 'ongoing_deals_screen.dart';
import 'admin_supplier_list.dart';
import 'admin_investor_list.dart';
import 'admin_consumer_list.dart';
import 'admin_pending_requests.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _unreadMessageCount = 0;
  Map<String, dynamic> _stats = {};
  List<dynamic> _rfqs = [];
  List<dynamic> _investors = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    await Future.wait([
      _checkUnreadMessages(),
      _fetchStats(),
      _loadRFQs(),
      _loadInvestors(),
    ]);
    if (mounted) setState(() => _isLoading = false);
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

  Future<void> _fetchStats() async {
    try {
      final token = await AuthService.getToken();
      final response = await http.get(
        Uri.parse('${getBaseUrl()}/api/admin/stats/dashboard'),
        headers: {
          'x-auth-token': token ?? '',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        setState(() {
          _stats = jsonDecode(response.body);
        });
      }
    } catch (e) {
      print('Error fetching stats: $e');
    }
  }

  Future<void> _loadRFQs() async {
    try {
      final token = await AuthService.getToken();
      final response = await http.get(
        Uri.parse('${getBaseUrl()}/api/rfqs/admin'),
        headers: {
          'Content-Type': 'application/json',
          'x-auth-token': token ?? '',
        },
      );
      if (response.statusCode == 200) {
        if (!mounted) return;
        setState(() => _rfqs = jsonDecode(response.body) as List<dynamic>);
      }
    } catch (e) {
      print('Error loading RFQs: $e');
    }
  }

  Future<void> _loadInvestors() async {
    try {
      final token = await AuthService.getToken();
      final response = await http.get(
        Uri.parse('${getBaseUrl()}/api/admin/investors'),
        headers: {
          'Content-Type': 'application/json',
          'x-auth-token': token ?? '',
        },
      );
      if (response.statusCode == 200) {
        if (!mounted) return;
        setState(() => _investors = jsonDecode(response.body) as List<dynamic>);
      }
    } catch (e) {
      print('Error loading investors: $e');
    }
  }

  Future<void> _assignInvestors(String rfqId) async {
    final dealIdController = TextEditingController();
    final investmentAmountController = TextEditingController();
    final selectedInvestorIds = <String>{};

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Send to investors'),
              content: SizedBox(
                width: double.maxFinite,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: dealIdController,
                        decoration: const InputDecoration(labelText: 'Deal ID'),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: investmentAmountController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Investment Amount',
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Choose investors',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (_investors.isEmpty)
                        const Text('No approved investors available.')
                      else
                        ..._investors.map((investor) {
                          final investorId =
                              investor['_id']?.toString() ??
                              investor['id']?.toString() ??
                              '';
                          return CheckboxListTile(
                            dense: true,
                            value: selectedInvestorIds.contains(investorId),
                            onChanged: (checked) {
                              setDialogState(() {
                                if (checked == true) {
                                  selectedInvestorIds.add(investorId);
                                } else {
                                  selectedInvestorIds.remove(investorId);
                                }
                              });
                            },
                            title: Text(
                              investor['businessName'] ??
                                  investor['email'] ??
                                  'Investor',
                            ),
                            subtitle: Text(investor['email'] ?? ''),
                          );
                        }),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Send'),
                ),
              ],
            );
          },
        );
      },
    );

    if (confirmed != true || selectedInvestorIds.isEmpty) return;

    try {
      final token = await AuthService.getToken();
      final response = await http.post(
        Uri.parse('${getBaseUrl()}/api/rfqs/$rfqId/assign-investors'),
        headers: {
          'Content-Type': 'application/json',
          'x-auth-token': token ?? '',
        },
        body: jsonEncode({
          'investorIds': selectedInvestorIds.toList(),
          'dealId': dealIdController.text.trim(),
          'investmentAmount': investmentAmountController.text.trim(),
        }),
      );
      if (response.statusCode == 200) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Deal sent to investors.')),
        );
        await _loadRFQs();
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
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
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: kBackground,
        appBar: AppBar(
          backgroundColor: kBackground,
          elevation: 0,
          title: const Text(
            'OSPERA',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: kGradientStart,
              letterSpacing: 2,
            ),
          ),
          centerTitle: true,
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Overview'),
              Tab(text: 'All Deals'),
            ],
          ),
          actions: [
            Stack(
              children: [
                IconButton(
                  icon: const Icon(Icons.mail_outline, color: kTextPrimary),
                  onPressed: () {
                    // Navigate to message center
                    // _navigateTo(const AdminMessageCenterScreen());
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
              child: GestureDetector(
                onTap: _logout,
                child: const Text(
                  'Logout',
                  style: TextStyle(color: kTextPrimary, fontSize: 16),
                ),
              ),
            ),
          ],
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : SafeArea(
                child: TabBarView(
                  children: [_buildOverviewTab(), _buildAllDealsTab()],
                ),
              ),
      ),
    );
  }

  Widget _buildOverviewTab() {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Column(
              children: [
                Text(
                  'Admin Dashboard',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: kTextPrimary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Manage your B2B platform efficiently',
                  style: TextStyle(fontSize: 16, color: kTextSecondary),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          if (_stats.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(bottom: 20),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF22304A),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStatItem(
                    'Total Users',
                    _stats['totalUsers']?.toString() ?? '0',
                  ),
                  _buildStatItem(
                    'Pending',
                    _stats['pendingUsers']?.toString() ?? '0',
                  ),
                  _buildStatItem(
                    'Approved',
                    _stats['approvedUsers']?.toString() ?? '0',
                  ),
                ],
              ),
            ),
          Expanded(
            child: GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              children: [
                DashboardCard(
                  title: 'Supplier Requests',
                  icon: Icons.business,
                  onTap: () => _navigateTo(const AdminSupplierList()),
                ),
                DashboardCard(
                  title: 'Consumer Requests',
                  icon: Icons.shopping_cart,
                  onTap: () => _navigateTo(const AdminConsumerList()),
                ),
                DashboardCard(
                  title: 'Investor Requests',
                  icon: Icons.trending_up,
                  onTap: () => _navigateTo(const AdminInvestorList()),
                ),
                DashboardCard(
                  title: 'Consumer Priority Ranking',
                  icon: Icons.star,
                  onTap: () =>
                      _navigateTo(const ConsumerPriorityRankingScreen()),
                ),
                DashboardCard(
                  title: 'Ongoing Deals',
                  icon: Icons.handshake,
                  onTap: () => _navigateTo(const OngoingDealsScreen()),
                ),
                DashboardCard(
                  title: 'Pending Requests',
                  icon: Icons.pending_actions,
                  onTap: () => _navigateTo(const AdminPendingRequests()),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAllDealsTab() {
    final allDeals = _rfqs.where((rfq) {
      final status = (rfq['status'] ?? '').toString();
      return status == 'accepted' || status == 'rejected';
    }).toList();

    return RefreshIndicator(
      onRefresh: _loadDashboardData,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'All Deals',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text('Accepted and rejected supplier deals.'),
          const SizedBox(height: 12),
          if (allDeals.isEmpty)
            const Text('No accepted or rejected deals yet.')
          else
            ...allDeals.map((rfq) => _buildDealCard(rfq)),
        ],
      ),
    );
  }

  Widget _buildDealCard(Map<String, dynamic> rfq) {
    final status = (rfq['status'] ?? 'pending').toString();
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    rfq['productName'] ?? 'Deal',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: status == 'accepted'
                        ? Colors.green.shade100
                        : Colors.red.shade100,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    status.toUpperCase(),
                    style: TextStyle(
                      color: status == 'accepted' ? Colors.green : Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('Consumer: ${rfq['consumerName'] ?? ''}'),
            Text('Quantity: ${rfq['quantity'] ?? ''}'),
            Text('Budget: ${rfq['budget'] ?? ''}'),
            if (rfq['supplierResponse'] is Map<String, dynamic>)
              Text(
                'Supplier Reply: ${rfq['supplierResponse']['status'] ?? ''}',
              ),
            if (status == 'rejected') ...[
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () =>
                      _assignInvestors(rfq['_id']?.toString() ?? ''),
                  icon: const Icon(Icons.trending_up),
                  label: const Text('Send to investors'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: kGradientStart,
          ),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: kTextSecondary),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
