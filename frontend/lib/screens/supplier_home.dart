import 'package:flutter/material.dart';
import '../constants.dart';

class SupplierHome extends StatelessWidget {
  const SupplierHome({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // OSPERA Branding Section
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [kGradientStart, kGradientEnd],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'OSPERA',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: kTextPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Helping Businesses Grow',
                  style: TextStyle(
                    fontSize: 16,
                    color: kTextPrimary,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Welcome Message
          const Text(
            'Welcome to Supplier Portal',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: kTextPrimary,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Manage your products, respond to RFQs, and track your orders all in one place.',
            style: TextStyle(fontSize: 14, color: kTextSecondary),
          ),
          const SizedBox(height: 24),

          // Quick Stats Section (Optional)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: kNeutralDivider,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatCard('3', 'Products'),
                _buildStatCard('2', 'RFQs'),
                _buildStatCard('1', 'Orders'),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Information Cards
          const Text(
            'Get Started',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: kTextPrimary,
            ),
          ),
          const SizedBox(height: 12),
          _buildInfoCard(
            'Add Your Products',
            'Showcase your products to potential buyers',
            Icons.add_box,
          ),
          const SizedBox(height: 12),
          _buildInfoCard(
            'Respond to RFQs',
            'View and accept purchase requests',
            Icons.request_quote,
          ),
          const SizedBox(height: 12),
          _buildInfoCard(
            'Track Orders',
            'Monitor your shipments and deliveries',
            Icons.local_shipping,
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String value, String label) {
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
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: kTextSecondary),
        ),
      ],
    );
  }

  Widget _buildInfoCard(String title, String description, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kNeutralDivider,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: kGradientStart, width: 1),
      ),
      child: Row(
        children: [
          Icon(icon, color: kGradientStart, size: 32),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: kTextPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(fontSize: 12, color: kTextSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
