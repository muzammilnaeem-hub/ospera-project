import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import '../services/auth_service.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  List pending = [];
  bool loading = false;

  @override
  void initState() {
    super.initState();
    fetchPending();
  }

  Future<void> fetchPending() async {
    setState(() => loading = true);
    final token = await AuthService.getToken();
    final base = dotenv.env['API_BASE_URL'] ?? 'http://localhost:5000';
    final res = await http.get(
      Uri.parse('$base/api/admin/pending'),
      headers: {'x-auth-token': token ?? ''},
    );
    if (res.statusCode == 200) {
      setState(() => pending = jsonDecode(res.body));
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Failed to fetch pending')));
    }
    setState(() => loading = false);
  }

  Future<void> approve(String id) async {
    final token = await AuthService.getToken();
    final base = dotenv.env['API_BASE_URL'] ?? 'http://localhost:5000';
    final res = await http.post(
      Uri.parse('$base/api/admin/approve/$id'),
      headers: {'x-auth-token': token ?? ''},
    );
    if (res.statusCode == 200) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Approved')));
      fetchPending();
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Approval failed')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin Panel')),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: pending.length,
              itemBuilder: (_, i) {
                final p = pending[i];
                return Card(
                  margin: const EdgeInsets.all(8),
                  child: ListTile(
                    title: Text(
                      p['authorizedPerson'] ?? p['email'] ?? 'No name',
                    ),
                    subtitle: Text(
                      'Role: ${p['role']}\nEmail: ${p['email'] ?? ''}',
                    ),
                    isThreeLine: true,
                    trailing: ElevatedButton(
                      onPressed: () => approve(p['_id']),
                      child: const Text('Approve'),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
