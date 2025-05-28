import 'package:flutter/material.dart';
import '../admin_funcinality/add_user.dart';
import '../admin_funcinality/add_admin.dart';
import '../admin_funcinality/add_employee.dart';
import '../admin_funcinality/add_product.dart';
import '../admin_funcinality/home_page.dart';
import '../widgets/main_scaffold.dart';
import '../login_selection.dart';

class MainScaffold extends StatelessWidget {
  final String adminName;
  final Widget body;
  final String title;

  const MainScaffold({
    super.key,
    required this.adminName,
    required this.body,
    this.title = 'Admin Dashboard',
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF3E8EDE),
        elevation: 4,
        centerTitle: true,
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: Color(0xFF3E8EDE)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.white,
                    child: Icon(
                      Icons.admin_panel_settings,
                      size: 30,
                      color: Color(0xFF3E8EDE),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    adminName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    "Administrator",
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(
                Icons.dashboard_outlined,
                color: Color(0xFF3E8EDE),
              ),
              title: const Text("Dashboard"),
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => HomePage(adminName: adminName),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.person_add_outlined,
                color: Color(0xFF3E8EDE),
              ),
              title: const Text("Add User"),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AddUserPage(adminName: adminName),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.admin_panel_settings,
                color: Color(0xFF3E8EDE),
              ),
              title: const Text("Add Admin"),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AddAdminPage(adminName: adminName),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.badge_outlined,
                color: Color(0xFF3E8EDE),
              ),
              title: const Text("Add Employee"),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AddEmployeePage(adminName: adminName),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.inventory_2_outlined,
                color: Color(0xFF3E8EDE),
              ),
              title: const Text("Add Product"),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AddProductPage(adminName: adminName),
                  ),
                );
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Logout', style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const LoginSelection(),
                  ),
                  (route) => false,
                );
              },
            ),
          ],
        ),
      ),
      body: body,
    );
  }
}
