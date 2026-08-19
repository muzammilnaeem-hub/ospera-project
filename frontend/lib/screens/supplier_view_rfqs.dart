import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import '../constants.dart';
import '../services/auth_service.dart';

class SupplierViewRFQs extends StatefulWidget {
  const SupplierViewRFQs({Key? key}) : super(key: key);

  @override
  State<SupplierViewRFQs> createState() => _SupplierViewRFQsState();
}

class _SupplierViewRFQsState extends State<SupplierViewRFQs> {
  List<dynamic> _rfqs = [];
  bool _isLoading = true;
  io.Socket? _socket;

  @override
  void initState() {
    super.initState();
    _connectSocket();
    _loadRFQs();
  }

  Future<void> _connectSocket() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('userId') ?? '';
    _socket = io.io(getBaseUrl(), <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': false,
    });
    _socket!.connect();
    _socket!.emit('join_room', {'role': 'supplier', 'userId': userId});
    _socket!.on('rfq_created', (_) => _loadRFQs());
    _socket!.on('rfq_status_changed', (_) => _loadRFQs());
  }

  Future<void> _loadRFQs() async {
    setState(() => _isLoading = true);
    try {
      final token = await AuthService.getToken();
      final response = await http.get(
        Uri.parse('${getBaseUrl()}/api/rfqs/supplier'),
        headers: {
          'Content-Type': 'application/json',
          'x-auth-token': token ?? '',
        },
      );
      if (response.statusCode == 200) {
        setState(() => _rfqs = jsonDecode(response.body) as List<dynamic>);
      }
    } catch (e) {
      debugPrint('Load RFQs error: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _respondToRFQ(
    String rfqId,
    String response, {
    String? quotation,
  }) async {
    try {
      final token = await AuthService.getToken();
      final responseBody = await http.post(
        Uri.parse('${getBaseUrl()}/api/rfqs/$rfqId/respond'),
        headers: {
          'Content-Type': 'application/json',
          'x-auth-token': token ?? '',
        },
        body: jsonEncode({'status': response, 'quotation': quotation ?? ''}),
      );
      if (responseBody.statusCode == 200) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              response == 'accepted'
                  ? 'RFQ accepted and sent to admin.'
                  : 'RFQ rejected.',
            ),
          ),
        );
        await _loadRFQs();
      } else {
        throw Exception('Unable to respond');
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Future<void> _confirmResponse(
    Map<String, dynamic> rfq,
    String response,
  ) async {
    if (response == 'accepted') {
      final quotationController = TextEditingController();
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Accept RFQ'),
          content: TextField(
            controller: quotationController,
            decoration: const InputDecoration(
              labelText: 'Quotation (optional)',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Accept'),
            ),
          ],
        ),
      );
      if (confirmed == true) {
        await _respondToRFQ(
          rfq['_id']?.toString() ?? '',
          'accepted',
          quotation: quotationController.text.trim(),
        );
      }
    } else {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Reject RFQ'),
          content: Text(
            'Reject RFQ from ${rfq['consumerName'] ?? 'consumer'}?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Reject'),
            ),
          ],
        ),
      );
      if (confirmed == true) {
        await _respondToRFQ(rfq['_id']?.toString() ?? '', 'rejected');
      }
    }
  }

  String _paymentTermsLabel(Map<String, dynamic> rfq) {
    final paymentType = (rfq['paymentType'] ?? 'cash').toString();
    if (paymentType == 'credit') {
      final days = (rfq['creditDays'] ?? '').toString();
      return days.isEmpty ? 'Credit' : 'Credit - $days days';
    }
    return 'Cash';
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'accepted':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return kGradientStart;
    }
  }

  @override
  void dispose() {
    _socket?.disconnect();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pendingCount = _rfqs
        .where((rfq) => rfq['status'] == 'pending')
        .length;

    return Scaffold(
      backgroundColor: kBackground,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  children: [
                    const Text(
                      'Incoming RFQs',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (pendingCount > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '$pendingCount new',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                if (_rfqs.isEmpty)
                  const Text('No RFQs available right now.')
                else
                  ..._rfqs.map(
                    (rfq) => Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              rfq['productName'] ?? 'RFQ',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text('Consumer: ${rfq['consumerName'] ?? ''}'),
                            Text('Quantity: ${rfq['quantity'] ?? ''}'),
                            Text('Budget: ${rfq['budget'] ?? ''}'),
                            Text('Payment Terms: ${_paymentTermsLabel(rfq)}'),
                            if ((rfq['deadline'] ?? '').toString().isNotEmpty)
                              Text('Deadline: ${rfq['deadline']}'),
                            if ((rfq['description'] ?? '')
                                .toString()
                                .isNotEmpty)
                              Text('Details: ${rfq['description']}'),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: _getStatusColor(
                                  rfq['status'] ?? 'pending',
                                ).withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                (rfq['status'] ?? 'pending')
                                    .toString()
                                    .toUpperCase(),
                                style: TextStyle(
                                  color: _getStatusColor(
                                    rfq['status'] ?? 'pending',
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            if ((rfq['status'] ?? 'pending') == 'pending')
                              Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton.icon(
                                      onPressed: () =>
                                          _confirmResponse(rfq, 'rejected'),
                                      icon: const Icon(Icons.close),
                                      label: const Text('Reject'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.red,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: ElevatedButton.icon(
                                      onPressed: () =>
                                          _confirmResponse(rfq, 'accepted'),
                                      icon: const Icon(Icons.check),
                                      label: const Text('Accept'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.green,
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            else
                              Text(
                                'Response submitted',
                                style: TextStyle(
                                  color: _getStatusColor(
                                    rfq['status'] ?? 'pending',
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
