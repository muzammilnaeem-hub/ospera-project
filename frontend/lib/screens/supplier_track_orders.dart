import 'package:flutter/material.dart';
import '../constants.dart';

class SupplierTrackOrders extends StatefulWidget {
  const SupplierTrackOrders({Key? key}) : super(key: key);

  @override
  State<SupplierTrackOrders> createState() => _SupplierTrackOrdersState();
}

class _SupplierTrackOrdersState extends State<SupplierTrackOrders> {
  String? _selectedOrderId;

  final List<Map<String, dynamic>> orders = [
    {
      'orderId': 'ORD-001',
      'companyName': 'ABC Import Private Limited',
      'product': 'Coconut Oil 190 kg drum',
      'quantity': '50 units',
      'status': 'Delivered',
      'timeline': [
        {'status': 'Order Placed', 'date': '2024-01-15', 'completed': true},
        {'status': 'Processing', 'date': '2024-01-16', 'completed': true},
        {'status': 'Shipped', 'date': '2024-01-18', 'completed': true},
        {'status': 'In Transit', 'date': '2024-02-05', 'completed': true},
        {'status': 'Delivered', 'date': '2024-02-15', 'completed': true},
      ],
    },
    {
      'orderId': 'ORD-002',
      'companyName': 'XYZ Foods Private Limited',
      'product': 'Palm Oil 70 kg drum',
      'quantity': '30 units',
      'status': 'In Transit',
      'timeline': [
        {'status': 'Order Placed', 'date': '2024-01-20', 'completed': true},
        {'status': 'Processing', 'date': '2024-01-21', 'completed': true},
        {'status': 'Shipped', 'date': '2024-01-23', 'completed': true},
        {'status': 'In Transit', 'date': '2024-02-05', 'completed': true},
        {'status': 'Delivered', 'date': '2024-02-20', 'completed': false},
      ],
    },
    {
      'orderId': 'ORD-003',
      'companyName': 'Global Trade Company',
      'product': 'White Oil 190 can / drum',
      'quantity': '20 units',
      'status': 'Delivered',
      'timeline': [
        {'status': 'Order Placed', 'date': '2024-01-25', 'completed': true},
        {'status': 'Processing', 'date': '2024-01-26', 'completed': true},
        {'status': 'Shipped', 'date': '2024-01-28', 'completed': true},
        {'status': 'In Transit', 'date': '2024-02-10', 'completed': true},
        {'status': 'Delivered', 'date': '2024-02-25', 'completed': true},
      ],
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      body: _selectedOrderId == null
          ? _buildOrderList()
          : _buildTrackingDetails(),
    );
  }

  Widget _buildOrderList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: orders.length,
      itemBuilder: (context, index) {
        final order = orders[index];
        return Card(
          color: kNeutralDivider,
          margin: const EdgeInsets.only(bottom: 16),
          child: ListTile(
            title: Text(
              'Order ${order['orderId']}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: kTextPrimary,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(
                  order['companyName'],
                  style: const TextStyle(color: kTextSecondary),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _getStatusColor(order['status']).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    order['status'],
                    style: TextStyle(
                      color: _getStatusColor(order['status']),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            trailing: const Icon(
              Icons.arrow_forward_ios,
              color: kGradientStart,
            ),
            onTap: () {
              setState(() {
                _selectedOrderId = order['orderId'];
              });
            },
          ),
        );
      },
    );
  }

  Widget _buildTrackingDetails() {
    final order = orders.firstWhere((o) => o['orderId'] == _selectedOrderId);
    final timeline = order['timeline'] as List;

    return Column(
      children: [
        // Header
        Container(
          color: kNeutralDivider,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: kGradientStart),
                    onPressed: () {
                      setState(() {
                        _selectedOrderId = null;
                      });
                    },
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Order ${order['orderId']}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: kTextPrimary,
                          ),
                        ),
                        Text(
                          order['companyName'],
                          style: const TextStyle(
                            color: kTextSecondary,
                            fontSize: 12,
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

        // Timeline
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Order Details
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: kNeutralDivider,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildDetailRow('Product:', order['product']),
                      const SizedBox(height: 12),
                      _buildDetailRow('Quantity:', order['quantity']),
                      const SizedBox(height: 12),
                      _buildDetailRow('Current Status:', order['status']),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Timeline
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Delivery Timeline',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: kTextPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Timeline Items
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: timeline.length,
                  itemBuilder: (context, index) {
                    final item = timeline[index];
                    final isCompleted = item['completed'] == true;
                    final isLast = index == timeline.length - 1;

                    return Column(
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Timeline Dot
                            Column(
                              children: [
                                Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: isCompleted
                                        ? kGradientStart
                                        : kTextSecondary,
                                    border: Border.all(
                                      color: isCompleted
                                          ? kGradientStart
                                          : kTextSecondary,
                                      width: 2,
                                    ),
                                  ),
                                  child: isCompleted
                                      ? const Icon(
                                          Icons.check,
                                          size: 14,
                                          color: Colors.white,
                                        )
                                      : null,
                                ),
                                if (!isLast)
                                  Container(
                                    width: 2,
                                    height: 60,
                                    color: isCompleted
                                        ? kGradientStart
                                        : kNeutralDivider,
                                  ),
                              ],
                            ),
                            const SizedBox(width: 16),

                            // Timeline Content
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item['status'],
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: isCompleted
                                            ? kTextPrimary
                                            : kTextSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      item['date'],
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: kTextSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: kTextSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              color: kTextPrimary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Delivered':
        return Colors.green;
      case 'In Transit':
        return Colors.orange;
      case 'Processing':
        return Colors.blue;
      case 'Shipped':
        return Colors.purple;
      default:
        return kGradientStart;
    }
  }
}
