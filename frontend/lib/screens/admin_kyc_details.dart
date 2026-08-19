import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../constants.dart';
import '../services/auth_service.dart';

class AdminKYCDetails extends StatefulWidget {
  final Map<String, dynamic> userData;

  const AdminKYCDetails({super.key, required this.userData});

  @override
  State<AdminKYCDetails> createState() => _AdminKYCDetailsState();
}

class _AdminKYCDetailsState extends State<AdminKYCDetails> {
  bool loading = false;

  Future<void> _approveUser() async {
    setState(() => loading = true);
    try {
      final token = await AuthService.getToken();
      final base = getBaseUrl();

      final response = await http.post(
        Uri.parse('$base/api/admin/approve/${widget.userData['_id']}'),
        headers: {
          'x-auth-token': token ?? '',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Supplier approved successfully!'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.of(context).pop(true);
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to approve: ${response.body}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      setState(() => loading = false);
    }
  }

  Future<void> _rejectUser() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reject Supplier'),
        content: const Text('Are you sure you want to reject this supplier?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              setState(() => loading = true);
              try {
                final token = await AuthService.getToken();
                final base = getBaseUrl();

                final response = await http.post(
                  Uri.parse('$base/api/admin/reject/${widget.userData['_id']}'),
                  headers: {
                    'x-auth-token': token ?? '',
                    'Content-Type': 'application/json',
                  },
                );

                if (response.statusCode == 200) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Supplier rejected'),
                        backgroundColor: Colors.orange,
                      ),
                    );
                    Navigator.of(context).pop(true);
                  }
                } else {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Failed to reject: ${response.body}'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              } finally {
                setState(() => loading = false);
              }
            },
            child: const Text('Reject', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.userData;

    return Scaffold(
      appBar: AppBar(
        title: const Text('KYC Details'),
        backgroundColor: kGradientStart,
        elevation: 0,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header Card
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
                          colors: [
                            kGradientStart,
                            kGradientStart.withOpacity(0.7),
                          ],
                        ),
                      ),
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user['businessName'] ?? 'N/A',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Status: ${user['status']?.toUpperCase() ?? 'UNKNOWN'}',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.white.withOpacity(0.9),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Contact Information Section
                  _buildSection('Contact Information', [
                    _buildDetailRow('Name', user['authorizedPerson'] ?? 'N/A'),
                    _buildDetailRow('Email', user['email'] ?? 'N/A'),
                    _buildDetailRow(
                      'Primary Contact',
                      user['contact'] ?? user['phoneNumber'] ?? 'N/A',
                    ),
                    _buildDetailRow(
                      'Secondary Contact',
                      user['secondaryContact'] ?? 'N/A',
                    ),
                  ]),
                  const SizedBox(height: 20),

                  // Business Information Section
                  _buildSection('Business Information', [
                    _buildDetailRow(
                      'Business Name',
                      user['businessName'] ?? 'N/A',
                    ),
                    _buildDetailRow('Location', user['location'] ?? 'N/A'),
                    _buildDetailRow('Website', user['website'] ?? 'N/A'),
                    _buildDetailRow(
                      'Description',
                      user['description'] ?? 'N/A',
                    ),
                  ]),
                  const SizedBox(height: 20),

                  // KYC/Registration Information Section
                  _buildSection('KYC/Registration Details', [
                    _buildDetailRow('CNIC', user['cnic'] ?? 'N/A'),
                    _buildDetailRow('NTN', user['ntn'] ?? 'N/A'),
                    _buildDetailRow('STN', user['stn'] ?? 'N/A'),
                  ]),
                  const SizedBox(height: 20),

                  // Investment/Business Information
                  if (user['investmentCapacity'] != null ||
                      user['monthlyBusiness'] != null)
                    Column(
                      children: [
                        _buildSection('Business Capacity', [
                          _buildDetailRow(
                            'Investment Capacity',
                            user['investmentCapacity'] ?? 'N/A',
                          ),
                          _buildDetailRow(
                            'Monthly Business Volume',
                            user['monthlyBusiness'] ?? 'N/A',
                          ),
                        ]),
                        const SizedBox(height: 20),
                      ],
                    ),

                  // Timestamps
                  _buildSection('Additional Information', [
                    _buildDetailRow(
                      'Registered On',
                      _formatDate(user['createdAt']),
                    ),
                    _buildDetailRow(
                      'Last Updated',
                      _formatDate(user['updatedAt']),
                    ),
                  ]),
                  const SizedBox(height: 30),

                  // Action Buttons
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: loading ? null : _approveUser,
                          icon: const Icon(Icons.check_circle),
                          label: const Text('Accept'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: loading ? null : _rejectUser,
                          icon: const Icon(Icons.cancel),
                          label: const Text('Reject'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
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
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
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
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.grey,
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: Colors.black87, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String? dateString) {
    if (dateString == null) return 'N/A';
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute}';
    } catch (e) {
      return dateString;
    }
  }
}
