import 'package:flutter/material.dart';

class Header extends StatelessWidget {
  final bool isAdmin;
  final VoidCallback onAdmin;
  final VoidCallback onSiswa;

  const Header({
    super.key,
    required this.isAdmin,
    required this.onAdmin,
    required this.onSiswa,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // ===== BACKGROUND WAVY =====
        Container(
          height: 200,
          width: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color.fromARGB(255, 182, 102, 197),
                Color.fromARGB(255, 192, 112, 180),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),

        // ===== CONTENT =====
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 40, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ===== TITLE ROW =====
              Row(
                children: const [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: Colors.white,
                    child: Icon(
                      Icons.school,
                      size: 28,
                      color: Color.fromARGB(255, 185, 67, 185),
                    ),
                  ),
                  SizedBox(width: 12),
                  Text(
                    'SAPRAS SEKOLAH',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // ===== TABS CARD =====
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    _tab('Admin', isAdmin, Icons.admin_panel_settings, onAdmin),
                    const SizedBox(width: 6),
                    _tab('Siswa', !isAdmin, Icons.person, onSiswa),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _tab(String text, bool active, IconData icon, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          height: 48,
          decoration: BoxDecoration(
            color: active ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            boxShadow: active
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.15),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : [],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: active ? const Color(0xFF1E3C72) : Colors.white,
              ),
              const SizedBox(width: 8),
              Text(
                text,
                style: TextStyle(
                  color: active ? const Color(0xFF1E3C72) : Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
