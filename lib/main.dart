import 'package:flutter/material.dart';
import 'page_real/login_page.dart';

void main() {
  runApp(const SaprasApp());
}

class SaprasApp extends StatelessWidget {
  const SaprasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SAPRAS Sekolah',
      home: const LoginPage(),
    );
  }
}
