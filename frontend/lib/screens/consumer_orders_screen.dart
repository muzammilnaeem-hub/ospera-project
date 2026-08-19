import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../constants.dart';
import '../services/auth_service.dart';

class ConsumerOrdersScreen extends StatefulWidget {
  const ConsumerOrdersScreen({super.key});

  @override
  State<ConsumerOrdersScreen> createState() => _ConsumerOrdersScreenState();
}

class _ConsumerOrdersScreenState extends State<ConsumerOrdersScreen> {
  List<dynamic> _rfqs = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    setState(() => _isLoading = true);
    try {
      final token = await AuthService.getToken();
      final response = await http.get(
        Uri.parse('${getBaseUrl()}/api/rfqs/consumer'),
        headers: {
          'Content-Type': 'application/json',
          'x-auth-token': token ?? '',
        },
      );

      if (response.statusCode == 200) {
        setState(() {
          _rfqs = jsonDecode(response.body) as List<dynamic>;
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Orders'),
        backgroundColor: kGradientStart,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _rfqs.isEmpty
          ? const Center(child: Text('No RFQs yet.'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _rfqs.length,
              itemBuilder: (context, index) {
                final rfq = _rfqs[index];
                final paymentTerms = rfq['paymentType'] == 'credit'
                    ? 'Credit - ${rfq['creditDays'] ?? ''} days'
                    : 'Cash';
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    title: Text(rfq['productName'] ?? 'RFQ'),
                    subtitle: Text(
                      'Status: ${rfq['status']}\nQuantity: ${rfq['quantity'] ?? ''}\nPayment Terms: $paymentTerms',
                    ),
                    trailing: const Icon(Icons.receipt_long),
                  ),
                );
              },
            ),
    );
  }
}
