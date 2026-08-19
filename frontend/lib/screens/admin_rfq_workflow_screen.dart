import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import '../constants.dart';
import '../services/auth_service.dart';

class AdminRFQWorkflowScreen extends StatefulWidget {
  const AdminRFQWorkflowScreen({super.key});

  @override
  State<AdminRFQWorkflowScreen> createState() => _AdminRFQWorkflowScreenState();
}

class _AdminRFQWorkflowScreenState extends State<AdminRFQWorkflowScreen> {
  List<dynamic> _rfqs = [];
  List<dynamic> _investors = [];
  bool _isLoading = true;
  io.Socket? _socket;

  @override
  void initState() {
    super.initState();
    _connectSocket();
    _loadRFQs();
    _loadInvestors();
  }

  Future<void> _connectSocket() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('userId') ?? '';

    _socket = io.io(getBaseUrl(), <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': false,
    });

    _socket!.connect();
    _socket!.emit('join_room', {'role': 'admin', 'userId': userId});
    _socket!.on('rfq_created', (_) => _loadRFQs());
    _socket!.on('rfq_status_changed', (_) => _loadRFQs());
    _socket!.on('investment_assigned', (_) => _loadRFQs());
    _socket!.on('investment_updated', (_) => _loadRFQs());
  }

  Future<void> _loadRFQs() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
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
      debugPrint('Load RFQs error: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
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
      debugPrint('Load investors error: $e');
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
              title: const Text('Create investment opportunity'),
              content: SizedBox(
                width: double.maxFinite,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: dealIdController,
                        decoration: const InputDecoration(
                          labelText: 'Deal ID',
                          hintText: 'DEAL-0001',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: investmentAmountController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Investment Amount',
                          hintText: '500000',
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Send to approved investors',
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
                  child: const Text('Send Opportunity'),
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
          const SnackBar(
            content: Text('Investment opportunity sent to investors.'),
          ),
        );
        await _loadRFQs();
      } else {
        throw Exception('Unable to assign investors');
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  void dispose() {
    _socket?.disconnect();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final allDeals = _rfqs.where((rfq) {
      final status = (rfq['status'] ?? '').toString();
      return status == 'accepted' || status == 'rejected';
    }).toList();

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Admin Workflow Center'),
          backgroundColor: kGradientStart,
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.assignment), text: 'RFQs'),
              Tab(icon: Icon(Icons.handshake), text: 'All Deals'),
              Tab(icon: Icon(Icons.people_alt), text: 'Investors'),
            ],
          ),
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : TabBarView(
                children: [
                  RefreshIndicator(
                    onRefresh: () async {
                      await _loadRFQs();
                      await _loadInvestors();
                    },
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        const Text(
                          'RFQs',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (_rfqs.isEmpty)
                          const Text('No RFQs found.')
                        else
                          ..._rfqs.map((rfq) => _buildRFQCard(rfq)),
                      ],
                    ),
                  ),
                  RefreshIndicator(
                    onRefresh: () async {
                      await _loadRFQs();
                      await _loadInvestors();
                    },
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        const Text(
                          'All Deals',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (allDeals.isEmpty)
                          const Text('No accepted or rejected deals yet.')
                        else
                          ...allDeals.map((rfq) => _buildRFQCard(rfq)),
                      ],
                    ),
                  ),
                  RefreshIndicator(
                    onRefresh: () async {
                      await _loadRFQs();
                      await _loadInvestors();
                    },
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        const Text(
                          'Approved Investors',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (_investors.isEmpty)
                          const Text('No approved investors found.')
                        else
                          ..._investors.map(
                            (investor) => _buildInvestorCard(investor),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildRFQCard(Map<String, dynamic> rfq) {
    final supplierResponse = rfq['supplierResponse'];
    final supplierName = supplierResponse is Map<String, dynamic>
        ? (supplierResponse['supplierName'] ?? '')
        : '';
    final supplierStatus = supplierResponse is Map<String, dynamic>
        ? (supplierResponse['status'] ?? 'pending')
        : (rfq['status'] ?? 'pending');
    final responseDate = supplierResponse is Map<String, dynamic>
        ? supplierResponse['respondedAt']
        : null;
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
                    rfq['productName'] ?? 'RFQ',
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
                    color: _statusColor(status).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    _statusLabel(status),
                    style: TextStyle(
                      color: _statusColor(status),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('Consumer: ${rfq['consumerName'] ?? ''}'),
            Text('Category: ${rfq['category'] ?? ''}'),
            Text('Quantity: ${rfq['quantity'] ?? ''}'),
            Text('Budget: ${rfq['budget'] ?? ''}'),
            Text('Payment Terms: ${_paymentTermsLabel(rfq)}'),
            if ((rfq['deadline'] ?? '').toString().isNotEmpty)
              Text('Deadline: ${rfq['deadline']}'),
            if ((rfq['description'] ?? '').toString().isNotEmpty)
              Text('Details: ${rfq['description']}'),
            const SizedBox(height: 8),
            Text(
              'Supplier: ${supplierName.isEmpty ? 'Awaiting response' : supplierName}',
            ),
            if (supplierStatus != 'pending')
              Text(
                'Supplier Response: ${supplierStatus.toString().toUpperCase()}',
              ),
            if (responseDate != null && responseDate.toString().isNotEmpty)
              Text('Response Date: ${_formatDate(responseDate.toString())}'),
            if (status == 'rejected') ...[
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () =>
                      _assignInvestors(rfq['_id']?.toString() ?? ''),
                  icon: const Icon(Icons.trending_up),
                  label: const Text('Convert to investment opportunity'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInvestorCard(Map<String, dynamic> investor) {
    final status = investor['currentInvestmentStatus'] ?? 'Active';
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              investor['businessName'] ?? investor['email'] ?? 'Investor',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 6),
            Text(
              'Contact: ${investor['contact'] ?? investor['phoneNumber'] ?? ''}',
            ),
            Text('Email: ${investor['email'] ?? ''}'),
            Text('Location: ${investor['location'] ?? ''}'),
            Text(
              'Monthly Amount: ${investor['totalMonthlyInvestmentAmount'] ?? 0}',
            ),
            Text('Active Investments: ${investor['activeInvestments'] ?? 0}'),
            Text(
              'Completed Investments: ${investor['completedInvestments'] ?? 0}',
            ),
            Text('Status: $status'),
          ],
        ),
      ),
    );
  }

  String _paymentTermsLabel(Map<String, dynamic> rfq) {
    final paymentType = (rfq['paymentType'] ?? 'cash').toString();
    if (paymentType == 'credit') {
      final days = (rfq['creditDays'] ?? '').toString();
      return days.isEmpty ? 'Credit' : 'Credit - $days days';
    }
    return 'Cash';
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'accepted':
      case 'assigned_to_investors':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return kGradientStart;
    }
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'accepted':
        return 'Accepted';
      case 'rejected':
        return 'Rejected';
      case 'assigned_to_investors':
        return 'Assigned';
      default:
        return 'Pending';
    }
  }

  String _formatDate(String value) {
    try {
      final date = DateTime.parse(value);
      return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    } catch (_) {
      return value;
    }
  }
}
