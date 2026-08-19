import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../constants.dart';
import '../services/auth_service.dart';

class ConsumerPriorityRankingScreen extends StatefulWidget {
  const ConsumerPriorityRankingScreen({super.key});

  @override
  State<ConsumerPriorityRankingScreen> createState() =>
      _ConsumerPriorityRankingScreenState();
}

class _ConsumerPriorityRankingScreenState
    extends State<ConsumerPriorityRankingScreen> {
  List<Map<String, dynamic>> _consumers = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchConsumers();
  }

  Future<void> _fetchConsumers() async {
    setState(() => _loading = true);
    try {
      final token = await AuthService.getToken();
      final response = await http.get(
        Uri.parse('${getBaseUrl()}/api/admin/consumers'),
        headers: {
          'x-auth-token': token ?? '',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _consumers = List<Map<String, dynamic>>.from(data);
          _loading = false;
        });
      } else {
        _showError('Failed to fetch consumers');
        setState(() => _loading = false);
      }
    } catch (e) {
      _showError('Error fetching consumers: $e');
      setState(() => _loading = false);
    }
  }

  Future<void> _updateConsumerTier(String consumerId, int newTier) async {
    try {
      final token = await AuthService.getToken();
      final response = await http.put(
        Uri.parse('${getBaseUrl()}/api/admin/set-priority/$consumerId'),
        headers: {
          'x-auth-token': token ?? '',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'priorityTier': newTier}),
      );

      print('API Response Status: ${response.statusCode}');
      print('API Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        if (responseData['success'] == true) {
          _showSuccess('Tier updated successfully');
          _fetchConsumers(); // Refresh the list
        } else {
          _showError(responseData['message'] ?? 'Failed to update tier');
        }
      } else {
        final responseData = jsonDecode(response.body);
        _showError(responseData['message'] ?? 'Failed to update tier');
      }
    } catch (e) {
      print('Error updating tier: $e');
      _showError('Error updating tier: $e');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.green),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      appBar: AppBar(
        backgroundColor: kBackground,
        elevation: 0,
        title: Text(
          'Consumer Priority Ranking',
          style: TextStyle(color: kTextPrimary, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: kTextPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(kGradientStart),
              ),
            )
          : _consumers.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.people_outline, size: 64, color: kTextSecondary),
                  const SizedBox(height: 16),
                  Text(
                    'No approved consumers found',
                    style: TextStyle(fontSize: 18, color: kTextSecondary),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _consumers.length,
              itemBuilder: (context, index) {
                final consumer = _consumers[index];
                return _buildConsumerCard(consumer);
              },
            ),
    );
  }

  Widget _buildConsumerCard(Map<String, dynamic> consumer) {
    final priorityTier = consumer['priorityTier'];

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: const Color(0xFF22304A),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.business, color: kGradientStart, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    consumer['businessName'] ?? 'Unknown Business',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: kTextPrimary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Contact: ${consumer['authorizedPerson'] ?? 'N/A'}',
              style: TextStyle(fontSize: 14, color: kTextSecondary),
            ),
            Text(
              'Email: ${consumer['email'] ?? 'N/A'}',
              style: TextStyle(fontSize: 14, color: kTextSecondary),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Text(
                  'Priority Tier: ',
                  style: TextStyle(fontSize: 14, color: kTextSecondary),
                ),
                _buildTierBadge(priorityTier),
                const Spacer(),
                DropdownButton<int>(
                  value: null, // Always show hint
                  hint: Text(
                    'Set Tier',
                    style: TextStyle(color: kGradientStart),
                  ),
                  dropdownColor: const Color(0xFF22304A),
                  style: TextStyle(color: kTextPrimary),
                  underline: Container(height: 2, color: kGradientStart),
                  items: [1, 2, 3]
                      .map(
                        (tier) => DropdownMenuItem<int>(
                          value: tier,
                          child: Text('Tier $tier'),
                        ),
                      )
                      .toList(),
                  onChanged: (newTier) {
                    if (newTier != null) {
                      _updateConsumerTier(consumer['_id'], newTier);
                    }
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTierBadge(dynamic priorityTier) {
    if (priorityTier == null) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.grey.withOpacity(0.3),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          'No Tier Assigned',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: kTextSecondary,
          ),
        ),
      );
    }

    final tierInfo = _getTierDisplayInfo(priorityTier);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: tierInfo.color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        tierInfo.label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }

  ({String label, Color color}) _getTierDisplayInfo(int tier) {
    switch (tier) {
      case 1:
        return (
          label: 'Bronze Tier 01',
          color: const Color(0xFFCD7F32),
        ); // Bronze color
      case 2:
        return (
          label: 'Silver Tier 02',
          color: const Color(0xFFC0C0C0),
        ); // Silver color
      case 3:
        return (
          label: 'Gold Tier 03',
          color: const Color(0xFFFFD700),
        ); // Gold color
      default:
        return (label: 'Unknown Tier', color: kTextSecondary);
    }
  }
}
