import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../constants.dart';
import '../services/auth_service.dart';

class AdminInvestorList extends StatefulWidget {
  const AdminInvestorList({super.key});

  @override
  State<AdminInvestorList> createState() => _AdminInvestorListState();
}

class _AdminInvestorListState extends State<AdminInvestorList> {
  // Hardcoded investors as per requirements
  final List<Map<String, dynamic>> hardcodedInvestors = [
    {
      'id': '1',
      'name': 'Mustakim Corporation',
      'email': 'info@mustakim-corp.com',
      'phone': '+92 (300) 1234567',
      'location': 'Karachi, Pakistan',
      'capacity': 'PKR 10 Million',
      'description':
          'Leading investment corporation in textile and manufacturing sector',
      'website': 'www.mustakim-corp.com',
      'established': '2010',
      'status': 'Active',
    },
    {
      'id': '2',
      'name': 'Zen Corporation',
      'email': 'contact@zen-corp.com',
      'phone': '+92 (300) 7654321',
      'location': 'Lahore, Pakistan',
      'capacity': 'PKR 15 Million',
      'description': 'Technology and infrastructure investment solutions',
      'website': 'www.zen-corp.com',
      'established': '2015',
      'status': 'Active',
    },
  ];

  List<dynamic> investors = [];
  bool loading = false;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    fetchInvestors();
  }

  Future<void> fetchInvestors() async {
    setState(() {
      loading = true;
      errorMessage = null;
    });

    try {
      // First try to fetch from backend
      final token = await AuthService.getToken();
      final base = getBaseUrl();

      final response = await http
          .get(
            Uri.parse('$base/api/admin/investors'),
            headers: {
              'x-auth-token': token ?? '',
              'Content-Type': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        setState(() {
          investors = data;
        });
      } else {
        // If backend fetch fails, use hardcoded data
        setState(() {
          investors = hardcodedInvestors;
          errorMessage = null;
        });
      }
    } catch (e) {
      // On error, use hardcoded data
      setState(() {
        investors = hardcodedInvestors;
        errorMessage = null;
      });
    } finally {
      setState(() => loading = false);
    }
  }

  void _viewInvestorDetails(Map<String, dynamic> investor) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(investor['name'] ?? 'Investor Details'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _detailItem('Name', investor['name'] ?? 'N/A'),
              _detailItem('Email', investor['email'] ?? 'N/A'),
              _detailItem('Phone', investor['phone'] ?? 'N/A'),
              _detailItem('Location', investor['location'] ?? 'N/A'),
              _detailItem('Investment Capacity', investor['capacity'] ?? 'N/A'),
              _detailItem('Website', investor['website'] ?? 'N/A'),
              _detailItem('Established', investor['established'] ?? 'N/A'),
              _detailItem('Status', investor['status'] ?? 'N/A'),
              const SizedBox(height: 12),
              Text(
                'Description:',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: kGradientStart,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                investor['description'] ?? 'N/A',
                style: const TextStyle(fontSize: 13),
              ),
            ],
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

  Widget _detailItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: kGradientStart,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 2),
          Text(value, style: const TextStyle(fontSize: 13)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Investors'),
        backgroundColor: kGradientStart,
        elevation: 0,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : investors.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.trending_up,
                    size: 80,
                    color: Colors.grey.withOpacity(0.5),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'No Investors',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: fetchInvestors,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: investors.length,
                itemBuilder: (context, index) {
                  final investor = investors[index];
                  return Card(
                    elevation: 4,
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(16),
                      leading: CircleAvatar(
                        backgroundColor: Colors.green,
                        child: Text(
                          (investor['name'] ?? 'I')[0].toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      title: Text(
                        investor['name'] ?? 'Unknown Investor',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 8),
                          Text(
                            'Location: ${investor['location'] ?? 'N/A'}',
                            style: const TextStyle(color: Colors.grey),
                          ),
                          Text(
                            'Capacity: ${investor['capacity'] ?? 'N/A'}',
                            style: const TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Status: ${investor['status'] ?? 'N/A'}',
                            style: const TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                      trailing: ElevatedButton(
                        onPressed: () => _viewInvestorDetails(investor),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                        ),
                        child: const Text('View'),
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
