import 'package:flutter/material.dart';
// main.dart
import 'package:foam/Login_pages/user_login.dart'; // correct this path

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: LoginPage(), // match the class name!
    );
  }
}
