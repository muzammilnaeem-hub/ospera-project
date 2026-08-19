import 'package:flutter/material.dart';
import '../constants.dart';

class SupplierOrders extends StatelessWidget {
  const SupplierOrders({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Hardcoded orders
    final List<Map<String, dynamic>> orders = [
      {
        'orderId': 'ORD-001',
        'companyName': 'ABC Import Private Limited',
        'product': 'Coconut Oil 190 kg drum',
        'quantity': '50 units',
        'orderDate': '2024-01-15',
        'deliveryDate': '2024-02-15',
        'status': 'Completed',
        'totalPrice': 'PKR 250,000',
      },
      {
        'orderId': 'ORD-002',
        'companyName': 'XYZ Foods Private Limited',
        'product': 'Palm Oil 70 kg drum',
        'quantity': '30 units',
        'orderDate': '2024-01-20',
        'deliveryDate': '2024-02-20',
        'status': 'In Transit',
        'totalPrice': 'PKR 180,000',
      },
      {
        'orderId': 'ORD-003',
        'companyName': 'Global Trade Company',
        'product': 'White Oil 190 can / drum',
        'quantity': '20 units',
        'orderDate': '2024-01-25',
        'deliveryDate': '2024-02-25',
        'status': 'Completed',
        'totalPrice': 'PKR 120,000',
      },
    ];

    return Scaffold(
      backgroundColor: kBackground,
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: orders.length,
        itemBuilder: (context, index) {
          final order = orders[index];
          return Card(
            color: kNeutralDivider,
            margin: const EdgeInsets.only(bottom: 16),
            child: ExpansionTile(
              title: Text(
                'Order ${order['orderId']}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: kTextPrimary,
                ),
              ),
              subtitle: Text(
                order['companyName'],
                style: const TextStyle(color: kTextSecondary),
              ),
              iconColor: kGradientStart,
              collapsedIconColor: kGradientStart,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildOrderDetail('Company:', order['companyName']),
                      const SizedBox(height: 12),
                      _buildOrderDetail('Product:', order['product']),
                      const SizedBox(height: 12),
                      _buildOrderDetail('Quantity:', order['quantity']),
                      const SizedBox(height: 12),
                      _buildOrderDetail('Order Date:', order['orderDate']),
                      const SizedBox(height: 12),
                      _buildOrderDetail(
                        'Delivery Date:',
                        order['deliveryDate'],
                      ),
                      const SizedBox(height: 12),
                      _buildOrderDetail('Total Price:', order['totalPrice']),
                      const SizedBox(height: 16),

                      // Status Badge
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: _getStatusColor(
                            order['status'],
                          ).withOpacity(0.2),
                          border: Border.all(
                            color: _getStatusColor(order['status']),
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Text(
                            'Status: ${order['status']}',
                            style: TextStyle(
                              color: _getStatusColor(order['status']),
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // View Details Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Viewing details for order ${order['orderId']}',
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.visibility),
                          label: const Text('View Full Details'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: kGradientStart,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildOrderDetail(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            color: kTextSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 14, color: kTextPrimary),
          ),
        ),
      ],
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Completed':
        return Colors.green;
      case 'In Transit':
        return Colors.orange;
      case 'Pending':
        return Colors.blue;
      case 'Cancelled':
        return Colors.red;
      default:
        return kGradientStart;
    }
  }
}
