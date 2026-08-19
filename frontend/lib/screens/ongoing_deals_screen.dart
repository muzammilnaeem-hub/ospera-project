import 'package:flutter/material.dart';
import '../constants.dart';

class OngoingDealsScreen extends StatefulWidget {
  const OngoingDealsScreen({super.key});

  @override
  State<OngoingDealsScreen> createState() => _OngoingDealsScreenState();
}

class _OngoingDealsScreenState extends State<OngoingDealsScreen> {
  // Sample data - replace with actual API call when backend is implemented
  final List<Map<String, dynamic>> _deals = [
    {
      'id': '1',
      'buyerName': 'ABC Manufacturing Ltd',
      'supplierName': 'Chemical Solutions Inc',
      'product': 'Industrial Solvent X-500',
      'status': 'In Progress',
      'amount': '₹2,50,000',
      'date': '2024-01-15',
    },
    {
      'id': '2',
      'buyerName': 'Tech Industries Corp',
      'supplierName': 'Premium Chemicals Ltd',
      'product': 'Specialty Polymer Blend',
      'status': 'Pending',
      'amount': '₹5,00,000',
      'date': '2024-01-12',
    },
    {
      'id': '3',
      'buyerName': 'Global Enterprises',
      'supplierName': 'Advanced Materials Co',
      'product': 'High-Grade Catalyst',
      'status': 'In Progress',
      'amount': '₹8,00,000',
      'date': '2024-01-10',
    },
    {
      'id': '4',
      'buyerName': 'Industrial Solutions Ltd',
      'supplierName': 'Chemical Innovations',
      'product': 'Bulk Acid Supply',
      'status': 'Completed',
      'amount': '₹3,20,000',
      'date': '2024-01-08',
    },
  ];

  @override
  void initState() {
    super.initState();
    // TODO: Fetch deals from backend API
    // _fetchDeals();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      appBar: AppBar(
        backgroundColor: kBackground,
        elevation: 0,
        title: Text(
          'Ongoing Deals',
          style: TextStyle(color: kTextPrimary, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: kTextPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: _deals.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.handshake_outlined,
                    size: 64,
                    color: kTextSecondary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No ongoing deals found',
                    style: TextStyle(fontSize: 18, color: kTextSecondary),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Backend implementation needed',
                    style: TextStyle(
                      fontSize: 14,
                      color: kTextSecondary.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _deals.length,
              itemBuilder: (context, index) {
                final deal = _deals[index];
                return _buildDealCard(deal);
              },
            ),
    );
  }

  Widget _buildDealCard(Map<String, dynamic> deal) {
    final status = deal['status'] as String;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: const Color(0xFF22304A),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with status
            Row(
              children: [
                Expanded(
                  child: Text(
                    deal['product'] ?? 'Unknown Product',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: kTextPrimary,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _getStatusColor(status),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    status,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Buyer info
            Row(
              children: [
                Icon(Icons.shopping_cart, color: kGradientStart, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Buyer: ${deal['buyerName'] ?? 'Unknown'}',
                    style: TextStyle(fontSize: 14, color: kTextSecondary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Supplier info
            Row(
              children: [
                Icon(Icons.business, color: kGradientStart, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Supplier: ${deal['supplierName'] ?? 'Unknown'}',
                    style: TextStyle(fontSize: 14, color: kTextSecondary),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Amount and date
            Row(
              children: [
                Text(
                  deal['amount'] ?? '₹0',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: kGradientStart,
                  ),
                ),
                const Spacer(),
                Text(
                  deal['date'] ?? '',
                  style: TextStyle(fontSize: 12, color: kTextSecondary),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'in progress':
        return Colors.blue;
      case 'pending':
        return Colors.orange;
      case 'completed':
        return Colors.green;
      default:
        return kTextSecondary;
    }
  }
}
