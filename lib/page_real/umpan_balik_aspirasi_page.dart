import 'package:flutter/material.dart';
import 'package:sarpras_maryam/page_real/status_pengaduan.dart';
import '../service/pengaduaan_sc.dart';

class UmpanBalikAspirasiPage extends StatefulWidget {
  final String kode;
  final Map<String, dynamic>? initialData;
  const UmpanBalikAspirasiPage({super.key, required this.kode, this.initialData});

  @override
  State<UmpanBalikAspirasiPage> createState() => _UmpanBalikAspirasiPageState();
}

class _UmpanBalikAspirasiPageState extends State<UmpanBalikAspirasiPage> {
  Map<String, dynamic>? data;
  bool loading = true;
  String error = '';

  @override
  void initState() {
    super.initState();
    // If initialData provided, show it immediately while still fetching latest from DB
    if (widget.initialData != null) {
      data = widget.initialData;
      loading = false;
      // fetch in background to refresh status/tanggapan
      fetchPengaduan();
    } else {
      fetchPengaduan();
    }
  }

  Future<void> fetchPengaduan() async {
    try {
      final result = await PengaduanService().getByKode(widget.kode);

      if (result != null) {
        setState(() {
          data = result;
          loading = false;
        });
      } else {
        setState(() {
          error = 'Data tidak ditemukan';
          loading = false;
        });
      }
    } catch (e) {
      setState(() {
        error = 'Gagal mengambil data';
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Umpan Balik Aspirasi'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : data == null
          ? Center(child: Text(error))
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Kode: ${data!['kode']}",
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text("NIS: ${data!['nis'] ?? '-'}"),
                      const SizedBox(height: 8),
                      Text("Status: ${data!['status']}"),
                      const Divider(height: 20),
                      Text("Kategori: ${data!['kategori']}"),
                      Text("Ruang: ${data!['ruang']}"),
                      Text("Kelas: ${data!['kelas']}"),
                      Text("Deskripsi:\n${data!['deskripsi']}"),
                      const SizedBox(height: 16),
                      const Text(
                        'Tanggapan Admin:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        data!['tanggapan'] ?? 'Belum ada tanggapan admin',
                        style: data!['tanggapan'] == null
                            ? const TextStyle(fontStyle: FontStyle.italic)
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.home),
        label: const Text('Menu Utama'),
        onPressed: () {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const PengaduanStatusPage()),
            (route) => false,
          );
        },
      ),
    );
  }
}
