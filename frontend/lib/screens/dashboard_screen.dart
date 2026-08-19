import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class DashboardScreen extends StatelessWidget {
  final Map<String, dynamic> role;
  DashboardScreen({required this.role});

  @override
  Widget build(BuildContext context) {
    final String r = role['role'] ?? 'user';
    final String name = role['name'] ?? '';

    return Scaffold(
      appBar: AppBar(title: Text('Dashboard')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Welcome ${name.isNotEmpty ? name : r}',
              style: TextStyle(fontSize: 22),
            ),
            SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                AuthService.logout();
                Navigator.of(context).pushReplacementNamed('/');
              },
              child: Text('Logout'),
            ),
          ],
        ),
      ),
    );
  }
}
