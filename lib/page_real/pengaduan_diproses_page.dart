import 'package:flutter/material.dart';

import '../service/pengaduaan_sc.dart';
import 'umpan_balik_aspirasi_page.dart';
// import '../model/pengaduan.dart';

class PengaduanDiprosesPage extends StatefulWidget {
  const PengaduanDiprosesPage({super.key});

  @override
  State<PengaduanDiprosesPage> createState() => _PengaduanDiprosesPageState();
}

class _PengaduanDiprosesPageState extends State<PengaduanDiprosesPage> {
  List data = [];
  List filteredData = [];
  TextEditingController searchController = TextEditingController();
  String? selectedKategori;
  String? selectedMonth;
  String? selectedYear;

  final List<String> kategoriOptions = ['Kursi', 'Meja', 'Proyektor'];
  final List<String> monthOptions = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  final PengaduanService service = PengaduanService();

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  // ================= AMBIL DATA DARI SQFLITE =================
  Future<void> fetchData() async {
    List<Map<String, dynamic>> result = await service.getByStatus('diproses');

    if (!mounted) return;
    setState(() {
      data = result;
      filteredData = data;
    });
  }

  // ================= SEARCH =================
  void searchPengaduan(String query) {
    final q = query.toLowerCase();
    setState(() {
      filteredData = data.where((item) {
        // Text search
        bool matchesText =
            item['kode'].toString().toLowerCase().contains(q) ||
            item['kategori'].toString().toLowerCase().contains(q) ||
            item['ruang'].toString().toLowerCase().contains(q) ||
            item['kelas'].toString().toLowerCase().contains(q) ||
            item['deskripsi'].toString().toLowerCase().contains(q);

        // Kategori filter
        bool matchesKategori =
            selectedKategori == null ||
            item['kategori'].toString() == selectedKategori;

        // Date/Month filter
        bool matchesDate = true;
        if (selectedMonth != null || selectedYear != null) {
          try {
            String tanggal = item['tanggal']?.toString() ?? '';
            if (tanggal.isNotEmpty) {
              List<String> parts = tanggal.split('-');
              if (parts.length >= 2) {
                String year = parts[0];
                String month = parts[1].padLeft(2, '0');

                if (selectedYear != null && year != selectedYear) {
                  matchesDate = false;
                }
                if (selectedMonth != null) {
                  int monthIndex = monthOptions.indexOf(selectedMonth!) + 1;
                  if (month != monthIndex.toString().padLeft(2, '0')) {
                    matchesDate = false;
                  }
                }
              }
            }
          } catch (e) {
            debugPrint('Error parsing date: $e');
          }
        }

        return matchesText && matchesKategori && matchesDate;
      }).toList();
    });
  }

  // ================= UPDATE STATUS =================
  Future<void> selesaiPengaduan(String kode) async {
    // kept for backward compatibility if called directly
    await service.updateStatus(kode, 'selesai');
    await fetchData();
    searchPengaduan(searchController.text);
  }

  Future<void> selesaiDenganPendapat(Map item) async {
    String pendapat = '';
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tulis Pendapat'),
        content: TextField(
          autofocus: true,
          onChanged: (v) => pendapat = v,
          decoration: const InputDecoration(
            hintText: 'Pendapat singkat untuk siswa',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Kirim'),
          ),
        ],
      ),
    );

    if (result == true) {
      await service.updateStatusAndTanggapan(item['kode'], 'selesai', pendapat);
      await fetchData();
      searchPengaduan(searchController.text);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pendapat dikirim, pengaduan selesai')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaduan Diproses'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // FILTER OPTIONS
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Filter',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    // Kategori Filter
                    Expanded(
                      child: DropdownButton<String>(
                        isExpanded: true,
                        hint: const Text('Kategori'),
                        value: selectedKategori,
                        items: [
                          const DropdownMenuItem(
                            value: null,
                            child: Text('Semua Kategori'),
                          ),
                          ...kategoriOptions.map(
                            (k) => DropdownMenuItem(value: k, child: Text(k)),
                          ),
                        ],
                        onChanged: (value) {
                          setState(() => selectedKategori = value);
                          searchPengaduan(searchController.text);
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Month Filter
                    Expanded(
                      child: DropdownButton<String>(
                        isExpanded: true,
                        hint: const Text('Bulan'),
                        value: selectedMonth,
                        items: [
                          const DropdownMenuItem(
                            value: null,
                            child: Text('Semua Bulan'),
                          ),
                          ...monthOptions.map(
                            (m) => DropdownMenuItem(value: m, child: Text(m)),
                          ),
                        ],
                        onChanged: (value) {
                          setState(() => selectedMonth = value);
                          searchPengaduan(searchController.text);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Year Filter
                DropdownButton<String>(
                  isExpanded: true,
                  hint: const Text('Tahun'),
                  value: selectedYear,
                  items: [
                    const DropdownMenuItem(
                      value: null,
                      child: Text('Semua Tahun'),
                    ),
                    const DropdownMenuItem(value: '2024', child: Text('2024')),
                    const DropdownMenuItem(value: '2025', child: Text('2025')),
                    const DropdownMenuItem(value: '2026', child: Text('2026')),
                  ],
                  onChanged: (value) {
                    setState(() => selectedYear = value);
                    searchPengaduan(searchController.text);
                  },
                ),
              ],
            ),
          ),

          // SEARCH BAR
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: searchController,
              onChanged: searchPengaduan,
              decoration: InputDecoration(
                hintText: 'Cari pengaduan...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          // LIST DATA
          Expanded(
            child: filteredData.isEmpty
                ? const Center(child: Text('Data tidak ditemukan'))
                : ListView.builder(
                    itemCount: filteredData.length,
                    itemBuilder: (context, index) {
                      final item = filteredData[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        child: ListTile(
                          title: Text(
                            "Kode: ${item['kode']}",
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Kategori: ${item['kategori']}"),
                              Text("Ruang: ${item['ruang']}"),
                              Text("Kelas: ${item['kelas']}"),
                              const SizedBox(height: 4),
                              Text(item['deskripsi']),
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              TextButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          UmpanBalikAspirasiPage(
                                            kode: item['kode'],
                                            initialData: item,
                                          ),
                                    ),
                                  );
                                },
                                child: const Text('REVIEW'),
                              ),
                              const SizedBox(width: 8),
                              ElevatedButton(
                                onPressed: () {
                                  selesaiDenganPendapat(item);
                                },
                                child: const Text('SELESAI'),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
