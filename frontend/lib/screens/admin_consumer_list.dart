import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../constants.dart';
import '../services/auth_service.dart';

class AdminConsumerList extends StatefulWidget {
  const AdminConsumerList({super.key});

  @override
  State<AdminConsumerList> createState() => _AdminConsumerListState();
}

class _AdminConsumerListState extends State<AdminConsumerList> {
  List<dynamic> consumers = [];
  bool loading = false;
  String? errorMessage;
  final TextEditingController _searchController = TextEditingController();
  List<dynamic> filteredConsumers = [];

  @override
  void initState() {
    super.initState();
    fetchConsumers();
    _searchController.addListener(_filterConsumers);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterConsumers() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      filteredConsumers = consumers
          .where(
            (consumer) =>
                (consumer['businessName'] ?? '')
                    .toString()
                    .toLowerCase()
                    .contains(query) ||
                (consumer['email'] ?? '').toString().toLowerCase().contains(
                  query,
                ) ||
                (consumer['authorizedPerson'] ?? '')
                    .toString()
                    .toLowerCase()
                    .contains(query),
          )
          .toList();
    });
  }

  Future<void> fetchConsumers() async {
    setState(() {
      loading = true;
      errorMessage = null;
    });

    try {
      final token = await AuthService.getToken();
      final base = getBaseUrl();

      final response = await http.get(
        Uri.parse('$base/api/admin/consumers'),
        headers: {
          'x-auth-token': token ?? '',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        setState(() {
          consumers = data;
          filteredConsumers = data;
        });
      } else {
        setState(() {
          errorMessage = 'Failed to fetch consumers (${response.statusCode})';
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error: ${e.toString()}';
      });
    } finally {
      setState(() => loading = false);
    }
  }

  Future<void> _deleteConsumer(String id) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Consumer'),
        content: const Text('Are you sure you want to delete this consumer?'),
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
                final base =
                    dotenv.env['API_BASE_URL'] ?? 'http://localhost:5000';

                final response = await http.delete(
                  Uri.parse('$base/api/admin/consumer/$id'),
                  headers: {
                    'x-auth-token': token ?? '',
                    'Content-Type': 'application/json',
                  },
                );

                if (response.statusCode == 200) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Consumer deleted successfully'),
                        backgroundColor: Colors.red,
                      ),
                    );
                    fetchConsumers();
                  }
                } else {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Failed to delete: ${response.body}'),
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
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _viewConsumerDetails(Map<String, dynamic> consumer) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Consumer Details'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _detailItem('Name', consumer['authorizedPerson'] ?? 'N/A'),
              _detailItem('Email', consumer['email'] ?? 'N/A'),
              _detailItem(
                'Phone',
                consumer['phoneNumber'] ?? consumer['contact'] ?? 'N/A',
              ),
              _detailItem('Location', consumer['location'] ?? 'N/A'),
              _detailItem('Status', consumer['status'] ?? 'N/A'),
              _detailItem('Registered On', _formatDate(consumer['createdAt'])),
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

  String _formatDate(String? dateString) {
    if (dateString == null) return 'N/A';
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return dateString;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Consumers'),
        backgroundColor: kGradientStart,
        elevation: 0,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    errorMessage ?? '',
                    style: const TextStyle(color: Colors.red, fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: fetchConsumers,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search consumers...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: filteredConsumers.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.shopping_cart,
                                size: 80,
                                color: Colors.grey.withOpacity(0.5),
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                'No Consumers',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const Text(
                                'No consumers found',
                                style: TextStyle(color: Colors.grey),
                              ),
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: fetchConsumers,
                          child: ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: filteredConsumers.length,
                            itemBuilder: (context, index) {
                              final consumer = filteredConsumers[index];
                              return Card(
                                elevation: 4,
                                margin: const EdgeInsets.only(bottom: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: ListTile(
                                  contentPadding: const EdgeInsets.all(16),
                                  leading: CircleAvatar(
                                    backgroundColor: Colors.orange,
                                    child: Text(
                                      (consumer['authorizedPerson'] ?? 'C')[0]
                                          .toUpperCase(),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  title: Text(
                                    consumer['authorizedPerson'] ??
                                        'Unknown Consumer',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const SizedBox(height: 8),
                                      Text(
                                        'Email: ${consumer['email'] ?? 'N/A'}',
                                        style: const TextStyle(
                                          color: Colors.grey,
                                        ),
                                      ),
                                      Text(
                                        'Status: ${consumer['status'] ?? 'N/A'}',
                                        style: TextStyle(
                                          color:
                                              consumer['status'] == 'approved'
                                              ? Colors.green
                                              : Colors.orange,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                  trailing: PopupMenuButton(
                                    itemBuilder: (context) => [
                                      PopupMenuItem(
                                        child: const Text('View Details'),
                                        onTap: () =>
                                            _viewConsumerDetails(consumer),
                                      ),
                                      PopupMenuItem(
                                        child: const Text(
                                          'Delete',
                                          style: TextStyle(color: Colors.red),
                                        ),
                                        onTap: () =>
                                            _deleteConsumer(consumer['_id']),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                ),
              ],
            ),
    );
  }
}
