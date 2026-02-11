import 'package:flutter/material.dart';
import 'admin_page.dart';
import 'siswa_page.dart';
import '../../widgets/header.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool isAdmin = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F4F8),
      body: Column(
        children: [
          Header(
            isAdmin: isAdmin,
            onAdmin: () => setState(() => isAdmin = true),
            onSiswa: () => setState(() => isAdmin = false),
          ),
          Expanded(child: isAdmin ? const AdminPage() : const SiswaPage()),
        ],
      ),
    );
  }
}
