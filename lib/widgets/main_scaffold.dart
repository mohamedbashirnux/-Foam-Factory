import 'package:flutter/material.dart';
import '../admin_funcinality/add_user.dart';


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
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(
                color: Color(0xFF3E8EDE),
              ),
              currentAccountPicture: const CircleAvatar(
                radius: 35,
                backgroundColor: Colors.white,
                child: Icon(
                  Icons.person,
                  size: 40,
                  color: Color(0xFF3E8EDE),
                ),
              ),
              accountName: Text(
                adminName,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              accountEmail: const Text(""),
            ),
            ListTile(
              leading: const Icon(Icons.person_add_alt_1, color: Color(0xFF3E8EDE)),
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
              leading: const Icon(Icons.admin_panel_settings, color: Color(0xFF3E8EDE)),
              title: const Text("Add Admin"),
              onTap: () {
                Navigator.pushNamed(context, '/add-admin');
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text("Logout"),
              onTap: () {
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
      body: body,
    );
  }
}
