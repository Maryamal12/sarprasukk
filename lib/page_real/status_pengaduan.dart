import 'package:flutter/material.dart';
import '../database/database_helper.dart';

class PengaduanStatusPage extends StatefulWidget {
  final String? nis; // bisa dikirim dari user login untuk filter

  const PengaduanStatusPage({super.key, this.nis});

  @override
  State<PengaduanStatusPage> createState() => _PengaduanStatusPageState();
}

class _PengaduanStatusPageState extends State<PengaduanStatusPage> {
  List<Map<String, dynamic>> pengaduanList = [];

  @override
  void initState() {
    super.initState();
    fetchPengaduan();
  }

  Future<void> fetchPengaduan() async {
    List<Map<String, dynamic>> data;

    if (widget.nis != null) {
      // user biasa, tampilkan pengaduan yang sesuai nis
      final db = await DatabaseHelper.instance.database;
      data = await db.query(
        'pengaduan',
        where: 'nis=?',
        whereArgs: [widget.nis],
        orderBy: 'created_at DESC',
      );
    } else {
      // admin, tampilkan semua pengaduan
      final db = await DatabaseHelper.instance.database;
      data = await db.query('pengaduan', orderBy: 'created_at DESC');
    }

    setState(() {
      pengaduanList = data;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Status Pengaduan'),
      ),
      body: ListView.builder(
        itemCount: pengaduanList.length,
        itemBuilder: (context, index) {
          final item = pengaduanList[index];
          return Card(
            margin: const EdgeInsets.all(8),
            child: ListTile(
              title: Text(item['kategori'] ?? ''),
              subtitle: Text('Status: ${item['status'] ?? 'Belum diproses'}\nDeskripsi: ${item['deskripsi'] ?? ''}'),
              trailing: Text(item['tanggapan'] ?? ''),
            ),
          );
        },
      ),
    );
  }
}
