import 'package:flutter/material.dart';
import '../widgets/main_scaffold.dart'; // 👈 import your custom layout

class AdminDashboard extends StatelessWidget {
  final String adminName;

  const AdminDashboard({super.key, required this.adminName});

  @override
  Widget build(BuildContext context) {
    return MainScaffold(
      adminName: adminName,
      title: 'Admin Dashboard',
      body: const Center(
        child: Text(
          'Welcome to the Admin Panel 👑',
          style: TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}
