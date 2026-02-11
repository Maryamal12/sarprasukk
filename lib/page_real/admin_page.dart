import 'package:flutter/material.dart';
import 'input_field.dart';
import 'main_card.dart';
import 'home_page.dart';
import '../service/auth.dart';

class AdminPage extends StatefulWidget {
  const AdminPage({super.key});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool _isLoading = false;

  Future<void> login() async {
    try {
      setState(() {
        _isLoading = true;
      });

      String username = usernameController.text.trim();
      String password = passwordController.text.trim();

      if (username.isEmpty || password.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Username dan Password wajib diisi')),
        );
        setState(() {
          _isLoading = false;
        });
        return;
      }

      final admin = await AuthService.login(username, password);

      if (!mounted) return;

      if (admin != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Selamat datang ${admin.username}')),
        );

        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const HomePage()),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Username atau Password salah')),
        );
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Login error: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          MainCard(
            child: Column(
              children: [
                InputField(hint: 'Username', controller: usernameController),
                const SizedBox(height: 12),
                InputField(
                  hint: 'Password',
                  obscure: true,
                  controller: passwordController,
                ),
                const SizedBox(height: 20),
                button(),
              ],
            ),
          ),
          const SizedBox(height: 30),
          const MainCard(
            child: Column(
              children: [
                Icon(
                  Icons.admin_panel_settings,
                  size: 80,
                  color: Color.fromARGB(255, 195, 160, 198),
                ),
                SizedBox(height: 10),
                Text(
                  'Admin Dashboard',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text('Kelola sarana dan prasarana sekolah'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget button() {
    return SizedBox(
      width: double.infinity,
      height: 45,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color.fromARGB(255, 151, 74, 141),
          foregroundColor: Colors.white,
          disabledBackgroundColor: Colors.grey,
        ),
        onPressed: _isLoading ? null : login,
        child: _isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : const Text('LOGIN'),
      ),
    );
  }
}
