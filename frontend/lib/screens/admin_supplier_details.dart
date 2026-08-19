import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../constants.dart';
import '../services/auth_service.dart';
import 'supplier_admin_chat.dart';
import 'dart:convert';

class AdminSupplierDetails extends StatefulWidget {
  final Map<String, dynamic> supplierData;

  const AdminSupplierDetails({super.key, required this.supplierData});

  @override
  State<AdminSupplierDetails> createState() => _AdminSupplierDetailsState();
}

class _AdminSupplierDetailsState extends State<AdminSupplierDetails> {
  bool loading = false;
  bool isSupplierFrozen = false;

  // Hardcoded RFQ data
  List<Map<String, dynamic>> pendingRFQs = [
    {
      'id': '1',
      'title': 'RFQ001 - Electronics Components',
      'quantity': '1000 units',
      'deadline': '2024-02-15',
      'status': 'Pending',
    },
    {
      'id': '2',
      'title': 'RFQ002 - Industrial Machinery Parts',
      'quantity': '500 units',
      'deadline': '2024-02-20',
      'status': 'Pending',
    },
  ];

  List<Map<String, dynamic>> completedOrders = [
    {
      'id': 'ORD001',
      'product': 'Steel Plates',
      'quantity': '5000 kg',
      'completedDate': '2024-01-20',
      'amount': 'PKR 250,000',
    },
    {
      'id': 'ORD002',
      'product': 'Plastic Components',
      'quantity': '2000 units',
      'completedDate': '2024-01-15',
      'amount': 'PKR 120,000',
    },
  ];

  void _viewPendingRFQs() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Pending RFQs'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            itemCount: pendingRFQs.length,
            itemBuilder: (context, index) {
              final rfq = pendingRFQs[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        rfq['title'],
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Quantity: ${rfq['quantity']}',
                        style: const TextStyle(fontSize: 12),
                      ),
                      Text(
                        'Deadline: ${rfq['deadline']}',
                        style: const TextStyle(fontSize: 12),
                      ),
                      Text(
                        'Status: ${rfq['status']}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.orange,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _viewCompletedOrders() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Completed Orders'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            itemCount: completedOrders.length,
            itemBuilder: (context, index) {
              final order = completedOrders[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Order #${order['id']}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Product: ${order['product']}',
                        style: const TextStyle(fontSize: 12),
                      ),
                      Text(
                        'Quantity: ${order['quantity']}',
                        style: const TextStyle(fontSize: 12),
                      ),
                      Text(
                        'Completed: ${order['completedDate']}',
                        style: const TextStyle(fontSize: 12),
                      ),
                      Text(
                        'Amount: ${order['amount']}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _freezeUnfreezeSupplier() async {
    final supplier = widget.supplierData;
    final supplierId = supplier['_id'] ?? supplier['id'];
    final currentStatus = isSupplierFrozen;

    try {
      setState(() => loading = true);

      final response = await http.post(
        Uri.parse('${getBaseUrl()}/api/admin/suppliers/$supplierId/freeze'),
        headers: {
          'Content-Type': 'application/json',
          'x-auth-token': (await AuthService.getToken()) ?? '',
        },
        body: jsonEncode({'frozen': !currentStatus}),
      );

      if (response.statusCode == 200) {
        setState(() {
          isSupplierFrozen = !isSupplierFrozen;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isSupplierFrozen
                  ? 'Supplier account frozen successfully'
                  : 'Supplier account unfrozen successfully',
            ),
            backgroundColor: isSupplierFrozen ? Colors.red : Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to update supplier status'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => loading = false);
    }
  }

  void _contactSupplier() {
    final supplier = widget.supplierData;
    final supplierName =
        supplier['authorizedPerson'] ?? supplier['businessName'] ?? 'Supplier';
    final email = supplier['email'] ?? 'N/A';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Contact Supplier'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Supplier Name: $supplierName',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text('Email: $email', style: const TextStyle(fontSize: 14)),
            const SizedBox(height: 12),
            const Text(
              'Tap the email below to copy it',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              // In a real app, you would use a clipboard package
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text('Email copied: $email')));
              Navigator.of(context).pop();
            },
            child: const Text('Copy Email'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _openChat() {
    final supplier = widget.supplierData;
    final supplierId = supplier['_id'] ?? supplier['id'] ?? '';
    final supplierName =
        supplier['businessName'] ?? supplier['authorizedPerson'] ?? 'Supplier';

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SupplierAdminChat(
          supplierId: supplierId,
          supplierName: supplierName,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final supplier = widget.supplierData;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Supplier Details',
          style: TextStyle(color: kTextPrimary),
        ),
        backgroundColor: kGradientStart,
        elevation: 0,
        iconTheme: const IconThemeData(color: kTextPrimary),
      ),
      backgroundColor: kBackground,
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header Card with gradient
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        gradient: LinearGradient(
                          colors: [kGradientStart, kGradientEnd],
                        ),
                      ),
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            supplier['businessName'] ?? 'N/A',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: kTextPrimary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Status: ${supplier['status']?.toUpperCase() ?? 'UNKNOWN'}',
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: kTextSecondary,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: isSupplierFrozen
                                      ? Colors.redAccent
                                      : Colors.greenAccent,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  isSupplierFrozen ? 'FROZEN' : 'ACTIVE',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: isSupplierFrozen
                                        ? Colors.white
                                        : Colors.black,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Business Information
                  _buildSection('Basic Information', [
                    _buildDetailRow(
                      'Business Name',
                      supplier['businessName'] ?? 'N/A',
                    ),
                    _buildDetailRow('Location', supplier['location'] ?? 'N/A'),
                    _buildDetailRow('Website', supplier['website'] ?? 'N/A'),
                    _buildDetailRow(
                      'Description',
                      supplier['description'] ?? 'N/A',
                    ),
                  ]),
                  const SizedBox(height: 20),

                  // Contact Information
                  _buildSection('Contact Information', [
                    _buildDetailRow(
                      'Authorized Person',
                      supplier['authorizedPerson'] ?? 'N/A',
                    ),
                    _buildDetailRow('Email', supplier['email'] ?? 'N/A'),
                    _buildDetailRow(
                      'Phone',
                      supplier['contact'] ?? supplier['phoneNumber'] ?? 'N/A',
                    ),
                    _buildDetailRow(
                      'Secondary Contact',
                      supplier['secondaryContact'] ?? 'N/A',
                    ),
                  ]),
                  const SizedBox(height: 20),

                  // Supplier Status
                  _buildSection('Supplier Approval', [
                    _buildDetailRow(
                      'Approval Status',
                      supplier['status']?.toUpperCase() ?? 'PENDING',
                    ),
                    _buildDetailRow(
                      'Approval Date',
                      supplier['approvalDate'] ?? 'Not yet approved',
                    ),
                  ]),
                  const SizedBox(height: 20),

                  // Action Buttons
                  Text(
                    'Supplier Actions',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: kGradientStart,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _viewPendingRFQs,
                          icon: const Icon(Icons.description),
                          label: const Text('Pending RFQs'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: kGradientStart,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _viewCompletedOrders,
                          icon: const Icon(Icons.check_circle),
                          label: const Text('View Completed Orders'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: kGradientEnd,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _contactSupplier,
                          icon: const Icon(Icons.email),
                          label: const Text('Contact This Supplier'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: kAccentHighlight,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _openChat,
                          icon: const Icon(Icons.chat),
                          label: const Text('Chat with Supplier'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: kGradientEnd,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _freezeUnfreezeSupplier,
                          icon: Icon(
                            isSupplierFrozen ? Icons.lock_open : Icons.lock,
                          ),
                          label: Text(
                            isSupplierFrozen
                                ? 'Unfreeze Supplier'
                                : 'Freeze Supplier',
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isSupplierFrozen
                                ? Colors.green
                                : Colors.redAccent,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: kGradientStart,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          color: kNeutralDivider,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(children: children),
          ),
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: kTextSecondary,
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: kTextPrimary, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
