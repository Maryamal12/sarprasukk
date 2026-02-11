import 'package:flutter/material.dart';
import 'dart:math';
// import 'aspirasi_data.dart';
import 'umpan_balik_aspirasi_page.dart';
import 'history_page.dart';
import '../model/pengaduan.dart';
import '../service/pengaduaan_sc.dart';

class SiswaPage extends StatefulWidget {
  const SiswaPage({super.key});

  @override
  State<SiswaPage> createState() => _SiswaPageState();
}

class _SiswaPageState extends State<SiswaPage> {
  final nisController = TextEditingController();
  final pengajuanController = TextEditingController();
  final kodeController = TextEditingController();
  final ruangController = TextEditingController();
  final kelasController = TextEditingController();

  String kategoriTerpilih = 'Kursi';
  String status = '';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    generateKodeUnik();
  }

  void generateKodeUnik() {
    final random = Random();
    final kode = "SP${random.nextInt(999999).toString().padLeft(6, '0')}";
    kodeController.text = kode;
  }

  Future<void> kirimPengajuan() async {
    try {
      setState(() {
        _isLoading = true;
        status = '';
      });

      if (nisController.text.isEmpty ||
          pengajuanController.text.isEmpty ||
          ruangController.text.isEmpty ||
          kelasController.text.isEmpty) {
        setState(() {
          status = '⚠️ Semua data wajib diisi';
          _isLoading = false;
        });
        return;
      }

      DateTime sekarang = DateTime.now();
      String tanggalFormatted =
          "${sekarang.year}-${sekarang.month.toString().padLeft(2, '0')}-${sekarang.day.toString().padLeft(2, '0')}";

      final pengaduan = Pengaduan(
        kode: kodeController.text,
        nis: nisController.text,
        kategori: kategoriTerpilih,
        ruang: ruangController.text,
        kelas: kelasController.text,
        deskripsi: pengajuanController.text,
        status: 'menunggu',
        tanggal: tanggalFormatted,
      );

      await PengaduanService().insertPengaduan(pengaduan.toMap());

      if (mounted) {
        setState(() {
          status = '✅ Pengaduan berhasil disimpan';
          _isLoading = false;
        });

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => UmpanBalikAspirasiPage(
              kode: kodeController.text,
              initialData: pengaduan.toMap(),
            ),
          ),
        );

        nisController.clear();
        pengajuanController.clear();
        ruangController.clear();
        kelasController.clear();
        kategoriTerpilih = 'Kursi';
        generateKodeUnik();
      }
    } catch (e) {
      debugPrint('Error kirim pengaduan: $e');
      setState(() {
        status = '❌ Error: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Form Pengaduan Siswa'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HistoryPage()),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: nisController,
              decoration: const InputDecoration(labelText: 'NIS'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: kodeController,
              readOnly: true,
              decoration: const InputDecoration(labelText: 'Kode'),
            ),
            const SizedBox(height: 10),

            DropdownButtonFormField<String>(
              initialValue: kategoriTerpilih,
              items: const [
                DropdownMenuItem(value: 'Kursi', child: Text('Kursi')),
                DropdownMenuItem(value: 'Meja', child: Text('Meja')),
                DropdownMenuItem(value: 'Proyektor', child: Text('Proyektor')),
              ],
              onChanged: (v) => setState(() => kategoriTerpilih = v!),
            ),

            const SizedBox(height: 10),
            TextField(
              controller: ruangController,
              decoration: const InputDecoration(labelText: 'Ruang'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: kelasController,
              decoration: const InputDecoration(labelText: 'Kelas'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: pengajuanController,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Deskripsi'),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 151, 74, 141),
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: Colors.grey,
                ),
                onPressed: _isLoading ? null : kirimPengajuan,
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                    : const Text(
                        'KIRIM PENGADUAN',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),

            const SizedBox(height: 20),
            if (status.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: status.contains('❌')
                      ? Colors.red.withValues(alpha: 0.1)
                      : status.contains('⚠️')
                      ? Colors.orange.withValues(alpha: 0.1)
                      : Colors.green.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: status.contains('❌')
                        ? Colors.red
                        : status.contains('⚠️')
                        ? Colors.orange
                        : Colors.green,
                  ),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    color: status.contains('❌')
                        ? Colors.red
                        : status.contains('⚠️')
                        ? Colors.orange
                        : Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
