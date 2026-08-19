import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../constants.dart';
import '../services/auth_service.dart';
import 'admin_supplier_details.dart';

class AdminSupplierList extends StatefulWidget {
  const AdminSupplierList({super.key});

  @override
  State<AdminSupplierList> createState() => _AdminSupplierListState();
}

class _AdminSupplierListState extends State<AdminSupplierList> {
  List<dynamic> suppliers = [];
  bool loading = false;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    fetchSuppliers();
  }

  Future<void> fetchSuppliers() async {
    setState(() {
      loading = true;
      errorMessage = null;
    });

    try {
      final token = await AuthService.getToken();
      final base = getBaseUrl();

      final response = await http.get(
        Uri.parse('$base/api/admin/suppliers'),
        headers: {
          'x-auth-token': token ?? '',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        setState(() {
          suppliers = data;
        });
      } else {
        setState(() {
          errorMessage = 'Failed to fetch suppliers (${response.statusCode})';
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

  void _viewSupplierDetails(Map<String, dynamic> supplier) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AdminSupplierDetails(supplierData: supplier),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Suppliers', style: TextStyle(color: kTextPrimary)),
        backgroundColor: kGradientStart,
        elevation: 0,
        iconTheme: const IconThemeData(color: kTextPrimary),
      ),
      backgroundColor: kBackground,
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    errorMessage ?? '',
                    style: const TextStyle(
                      color: Colors.redAccent,
                      fontSize: 16,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: fetchSuppliers,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kGradientStart,
                    ),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            )
          : suppliers.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.business_center,
                    size: 80,
                    color: kTextSecondary.withOpacity(0.5),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'No Suppliers',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: kTextPrimary,
                    ),
                  ),
                  const Text(
                    'No approved suppliers found',
                    style: TextStyle(color: kTextSecondary),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: fetchSuppliers,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: suppliers.length,
                itemBuilder: (context, index) {
                  final supplier = suppliers[index];
                  return Card(
                    elevation: 4,
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    color: kNeutralDivider,
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(16),
                      leading: CircleAvatar(
                        backgroundColor: kGradientStart,
                        child: Text(
                          (supplier['businessName'] ?? 'S')[0].toUpperCase(),
                          style: const TextStyle(
                            color: kTextPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      title: Text(
                        supplier['businessName'] ?? 'Unknown',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: kTextPrimary,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 8),
                          Text(
                            'Contact: ${supplier['authorizedPerson'] ?? 'N/A'}',
                            style: const TextStyle(color: kTextSecondary),
                          ),
                          Text(
                            'Email: ${supplier['email'] ?? 'N/A'}',
                            style: const TextStyle(color: kTextSecondary),
                          ),
                          Text(
                            'Location: ${supplier['location'] ?? 'N/A'}',
                            style: const TextStyle(color: kTextSecondary),
                          ),
                        ],
                      ),
                      trailing: ElevatedButton(
                        onPressed: () => _viewSupplierDetails(supplier),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kGradientStart,
                        ),
                        child: const Text(
                          'Details',
                          style: TextStyle(color: kTextPrimary),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
